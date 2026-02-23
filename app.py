import json
import sqlite3
import datetime
import uuid
from flask import Flask, request, jsonify
from flask_cors import CORS
from web3 import Web3

app = Flask(__name__)
CORS(app)

DB_NAME = "vericycle.db"

def init_db():
    conn = sqlite3.connect(DB_NAME)
    c = conn.cursor()
    # 1. Consumer Entity (REMOVED DOB)
    c.execute('''CREATE TABLE IF NOT EXISTS consumers (id TEXT PRIMARY KEY, email TEXT UNIQUE, password TEXT, alias TEXT)''')
    # 2. Retailer Entity 
    c.execute('''CREATE TABLE IF NOT EXISTS retailers (id TEXT PRIMARY KEY, email TEXT UNIQUE, password TEXT, business_name TEXT, location TEXT)''')
    # 3. Service Center Entity (CHANGED: established -> location)
    c.execute('''CREATE TABLE IF NOT EXISTS service_centers (id TEXT PRIMARY KEY, email TEXT UNIQUE, password TEXT, business_name TEXT, location TEXT)''')
    # 4. Product Registry
    c.execute('''CREATE TABLE IF NOT EXISTS products (serial TEXT PRIMARY KEY, owner_id TEXT, retailer_id TEXT, model_name TEXT, minted_at TEXT)''')
    
    conn.commit()
    conn.close()
    print("✅ Multi-Entity Database Initialized (SQLite)")

init_db()

ganache_url = "http://127.0.0.1:7545"
web3 = Web3(Web3.HTTPProvider(ganache_url))
web3.eth.default_account = web3.eth.accounts[0]

# --- PASTE GANACHE CONTRACT DETAILS HERE ---
contract_address = "0xf9aeD0f327c5bD103a84b6CfC89B8EA520118278"
with open('abi.json','r') as file:
	contract_abi = json.load(file)

try:
    contract = web3.eth.contract(address=contract_address, abi=contract_abi)
    print("✅ Connected to Ganache Blockchain")
except:
    print("❌ Blockchain Connection Failed")

# --- AUTH ENDPOINTS ---
@app.route('/api/register', methods=['POST'])
def register():
    data = request.json
    role = data['role']
    short_uuid = str(uuid.uuid4())[:8].upper() # 8-character hash
    
    try:
        conn = sqlite3.connect(DB_NAME)
        c = conn.cursor()
        
        # Route to respective tables and assign prefixed PKs
        if role == 'Consumer':
            new_id = f"CON-{short_uuid}"
            # REMOVED DOB from INSERT statement
            c.execute("INSERT INTO consumers (id, email, password, alias) VALUES (?, ?, ?, ?)", 
                      (new_id, data['email'], data['password'], data['full_name']))
        elif role == 'Retailer':
            new_id = f"RET-{short_uuid}"
            c.execute("INSERT INTO retailers (id, email, password, business_name, location) VALUES (?, ?, ?, ?, ?)", 
                      (new_id, data['email'], data['password'], data['full_name'], data.get('location')))
        elif role == 'Service':
            new_id = f"SVC-{short_uuid}"
            c.execute("INSERT INTO service_centers (id, email, password, business_name, location) VALUES (?, ?, ?, ?, ?)", 
                      (new_id, data['email'], data['password'], data['full_name'], data.get('location')))
            
        conn.commit()
        conn.close()
        return jsonify({"status": "Success", "message": f"{role} Node Initialized", "user_id": new_id}), 200
    except sqlite3.IntegrityError:
        return jsonify({"status": "Error", "message": "Address already registered"}), 400
    except Exception as e:
        return jsonify({"status": "Error", "message": str(e)}), 500

@app.route('/api/login', methods=['POST'])
def login():
    data = request.json
    conn = sqlite3.connect(DB_NAME)
    c = conn.cursor()
    
    # Check Consumers
    c.execute("SELECT id, alias FROM consumers WHERE email=? AND password=?", (data['email'], data['password']))
    user = c.fetchone()
    if user: return jsonify({"status": "Success", "role": "Consumer", "user_id": user[0], "name": user[1]}), 200
    
    # Check Retailers
    c.execute("SELECT id, business_name FROM retailers WHERE email=? AND password=?", (data['email'], data['password']))
    user = c.fetchone()
    if user: return jsonify({"status": "Success", "role": "Retailer", "user_id": user[0], "name": user[1]}), 200
    
    # Check Service Centers
    c.execute("SELECT id, business_name FROM service_centers WHERE email=? AND password=?", (data['email'], data['password']))
    user = c.fetchone()
    if user: return jsonify({"status": "Success", "role": "Service", "user_id": user[0], "name": user[1]}), 200

    conn.close()
    return jsonify({"status": "Error", "message": "Invalid Passkey or Node Address"}), 401

def get_consumer_id_by_email(email):
    conn = sqlite3.connect(DB_NAME)
    c = conn.cursor()
    c.execute("SELECT id FROM consumers WHERE email=?", (email,))
    result = c.fetchone()
    conn.close()
    return result[0] if result else None

# --- CORE BLOCKCHAIN ENDPOINTS ---
@app.route('/api/mint', methods=['POST'])
def mint_warranty():
    data = request.json
    retailer_id = data['retailer_id'] 
    
    target_owner_id = data.get('owner_id') 
    
    conn = sqlite3.connect(DB_NAME)
    c = conn.cursor()
    
    c.execute("SELECT id FROM consumers WHERE id=?", (target_owner_id,))
    if not c.fetchone():
        conn.close()
        return jsonify({"status": "Error", "message": "Consumer Wallet ID not found in Registry"}), 404
        
    try:
        tx_hash = contract.functions.createWarranty(data['serial'], target_owner_id, retailer_id, int(data.get('validity', 365))).transact()
        web3.eth.wait_for_transaction_receipt(tx_hash)
        
        c.execute("INSERT INTO products (serial, owner_id, retailer_id, model_name, minted_at) VALUES (?, ?, ?, ?, ?)", 
                  (data['serial'], target_owner_id, retailer_id, data.get('model_name', 'Generic Device'), str(datetime.datetime.now())))
        conn.commit()
        conn.close()
        
        return jsonify({"status": "Success", "message": "Asset Minted to Ledger"}), 200
    except Exception as e:
        conn.close()
        return jsonify({"status": "Error", "message": str(e)}), 400

@app.route('/api/add_log', methods=['POST'])
def add_log():
    data = request.json
    try:
        tx_hash = contract.functions.addServiceLog(data['serial'], data['center_id'], data['details']).transact()
        web3.eth.wait_for_transaction_receipt(tx_hash)
        return jsonify({"status": "Success", "message": "Service Block Injected"}), 200
    except Exception as e:
        return jsonify({"status": "Error", "message": str(e)}), 400

@app.route('/api/transfer', methods=['POST'])
def transfer():
    data = request.json
    new_owner_id = data.get('new_owner_id') 
    
    conn = sqlite3.connect(DB_NAME)
    c = conn.cursor()
    
    c.execute("SELECT id FROM consumers WHERE id=?", (new_owner_id,))
    if not c.fetchone():
        conn.close()
        return jsonify({"status": "Error", "message": "Recipient Wallet ID not found in Registry"}), 404
        
    try:
        tx_hash = contract.functions.transferOwnership(data['serial'], new_owner_id).transact()
        web3.eth.wait_for_transaction_receipt(tx_hash)
        
        c.execute("UPDATE products SET owner_id=? WHERE serial=?", (new_owner_id, data['serial']))
        conn.commit()
        conn.close()
        return jsonify({"status": "Success", "message": "Smart Transfer Executed"}), 200
    except Exception as e:
        conn.close()
        return jsonify({"status": "Error", "message": str(e)}), 400

@app.route('/api/my_products', methods=['GET'])
def get_my_products():
    user_id = request.args.get('user_id')
    conn = sqlite3.connect(DB_NAME)
    conn.row_factory = sqlite3.Row
    c = conn.cursor()
    c.execute("SELECT * FROM products WHERE owner_id=?", (user_id,))
    rows = c.fetchall()
    conn.close()
    return jsonify({"status": "Success", "products": [dict(row) for row in rows]}), 200

@app.route('/api/history/<serial>', methods=['GET'])
def get_history(serial):
    try:
        details = contract.functions.getProductDetails(serial).call()
        log_count = contract.functions.getHistoryCount(serial).call()
        history = []
        for i in range(log_count):
            log = contract.functions.getLog(serial, i).call()
            history.append({"timestamp": log[0], "center": log[1], "details": log[2]})
        
        return jsonify({
            "serial": details[0], 
            "owner": details[1], 
            "retailer": details[2], 
            "valid_until": details[4], 
            "is_active": details[5], 
            "history": history
        }), 200
    except Exception as e:
        return jsonify({"status": "Error", "message": "Asset not found on chain"}), 404

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)