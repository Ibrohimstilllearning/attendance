from flask import Flask, request, jsonify
import sqlite3
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

DB_NAME = "karyawan.db"

def get_db_connection():
    conn = sqlite3.connect(DB_NAME)
    conn.row_factory = sqlite3.Row
    return conn

@app.route('/api/absen', methods=['GET'])
def get_absen():
    conn = get_db_connection()
    absen = conn.execute('SELECT * FROM data').fetchall()
    conn.close()
    return jsonify([dict(row) for row in absen])

@app.route('/api/absen', methods=['POST'])
def add_siswa():
    data = request.get_json()
    nama = data.get('nama')
    date = data.get('date')
    masuk = data.get('masuk')
    pulang = data.get('pulang')
    keterangan = data.get('keterangan')
    #indentasi block harus sama
    if not nama or not date or not masuk or not pulang or not keterangan:
        return jsonify({'error' : 'data hilang/tidak ditemukan'}), 200
    
    conn = get_db_connection()
    conn.execute(
        'INSERT INTO data (nama, date, masuk, pulang, keterangan) values (?,?,?,?,?)',
        (nama, date, masuk, pulang, keterangan))
    conn.commit()
    conn.close()
    return jsonify({'message' : 'Data berhasil ditambah'})

@app.route('/api/absen/<int:id>', methods=['PUT'])
def update_absen(id):
    data = request.get_json()
    nama = data.get('nama')
    date = data.get('date')
    masuk = data.get('masuk')
    pulang = data.get('pulang')
    keterangan = data.get('keterangan')

    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute('SELECT * FROM data WHERE id=?', (id,))
    absen = cursor.fetchone()
    if absen is None:
        conn.close()
        return jsonify({'error': 'Tidak ada data'}), 404

    cursor.execute(
        'UPDATE data SET nama=?, date=?, masuk=?, pulang=?, keterangan=? WHERE id=?', (nama, date, masuk, pulang, keterangan, id)
    )
    conn.commit()
    conn.close()
    return jsonify({'message' : 'Data berhasil di update'})

@app.route('/api/absen/<int:id>', methods=['DELETE'])
def delete_absen(id):
    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute('SELECT * FROM data WHERE id=?', (id,))
    absen = cursor.fetchone()
    if absen is None:
        conn.close()
        return jsonify({'error': 'Data hilang/Tidak ditemukan'}), 404
    
    cursor.execute('DELETE FROM data WHERE id=?', (id,))
    conn.commit()
    conn.close()
    return jsonify({'message': 'Data berhasil dibuang'})

if __name__ == '__main__':
    app.run(host='192.168.1.211', port=5000)


