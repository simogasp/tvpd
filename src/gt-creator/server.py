#!/usr/bin/env python
 
"""
Simple HTTP Server
"""

import BaseHTTPServer 
import json
import numpy as np
import os
import scipy.io as sio
import SimpleHTTPServer
import sys
from urlparse import urlparse
import webbrowser
 
class MainHandler(SimpleHTTPServer.SimpleHTTPRequestHandler):

    def end_headers (self):
        self.send_header('Access-Control-Allow-Origin', '*')
        BaseHTTPServer.BaseHTTPRequestHandler.end_headers(self)

    def do_OPTIONS(self):           
        self.send_response(200, "ok")   
        self.send_header('Access-Control-Allow-Origin', '*')                
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header("Access-Control-Allow-Headers", "X-Requested-With, Content-Type")

    def display_editor(self):
        try:
            # Always read in binary mode. Opening files in text mode may cause
            # newline translations, making the actual size of the content
            # transmitted *less* than the content-length!
            f = open("editor.html", 'rb')
        except IOError:
            self.send_error(404, "File not found")        

        self.send_response(200)
        self.send_header("Content-type", "text/html")
        self.end_headers()
        print "Processing", self.images[MainHandler.image_nb]
        data = f.read().replace("image_demo.jpg", self.images[MainHandler.image_nb])
        self.wfile.write( data )

    def do_GET(self):
        if self.path == "/prev":
            MainHandler.image_nb -= 1
            if MainHandler.image_nb < 0:
                MainHandler.image_nb = 0
            self.display_editor()
        elif self.path == "/next":
            MainHandler.image_nb += 1
            if MainHandler.image_nb >= len(self.images):
                MainHandler.image_nb -= 1
                self.send_response(302)
                self.send_header("Location", "/end.html")
                self.end_headers()
            else:
                self.display_editor()
        elif self.path != "/":
            SimpleHTTPServer.SimpleHTTPRequestHandler.do_GET(self)
        else:
            self.display_editor()

    def do_POST(self):
        self.send_header('Access-Control-Allow-Origin', '*')

        if self.path == "/save":
            try:
                data_string = self.rfile.read(int(self.headers['Content-Length']))
                data = json.loads(data_string)
                fpath = urlparse(data["image"]).path[1:]
                image_fname = os.path.splitext(os.path.basename(fpath))[0]
                dirname = os.path.dirname(fpath)
                segments_fname = os.path.join(dirname, image_fname)

                segments = []
                vp_association = []
                for i in range(3):
                    segments.extend(data["data"]["segments"][i])
                    vp_association.extend([i+1]*len(data["data"]["segments"][i]))

                matData = {}
                matFname = segments_fname + ".mat"
                if os.path.exists(matFname):
                    matData = sio.loadmat(matFname)
                matData.update({
                    "vp_association": np.matrix(vp_association),
                    "segments": np.matrix(segments)})
                sio.savemat(matFname, matData)

                with open(segments_fname + ".txt", 'w+') as f:
                    f.write(json.dumps(data["data"]))
                    f.close()
                    self.send_response(200)
                    self.end_headers()
                    return
            except Exception as e:
                print e
        self.send_response(400)
        self.end_headers()

 
def main(port, images):
    try:
        MainHandler.images = images
        MainHandler.image_nb = 0
        server = BaseHTTPServer.HTTPServer(('', port), MainHandler)
        print 'Ensure you are running this script from the folder of the html pages'
        print 'Ground truth generator serving on http://127.0.0.1:%d' % port
        print 'For images', images
        webbrowser.open("http://127.0.0.1:%d" % port, new=2)
        server.serve_forever()
    except KeyboardInterrupt:
        print '^C received, shutting down the server'
        server.socket.close()
 
if __name__ == '__main__':
    port = 8000
    if len(sys.argv[1:]) > 0:
        main(port, sys.argv[1:])
    else:
        print "Usage: %s images_to_annotate" % sys.argv[0]
    