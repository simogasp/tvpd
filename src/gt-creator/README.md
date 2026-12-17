# Line segment editor

A HTML line segments editor

## Usage

1. Copy your image files in the folder of [server.py](server.py)
2. `python2 server.py images-filenames-to-annotate`
3. A server is started on the `port 8000`
4. The page <http://127.0.0.1:8000> is automatically opened in your default web browser
5. You can draw your segments. Press the "save" button to generate the image-filename.txt and image-filename.mat files

## Output

* An image-filename.txt file with line segments in the JSON format is written.
* An image-filename.mat file with the lines segments.
See the dataset [README](../../tvpd_dataset/README.md) for details on the format of these files.

## Citation

If you use this dataset or code in your research, please cite the following paper:

```bibtex
@inproceedings{angladon2015,
  TITLE = {{The toulouse vanishing points dataset}},
  AUTHOR = {Angladon, Vincent and Gasparini, Simone and Charvillat, Vincent},
  BOOKTITLE = {{Proceedings of the 6th ACM Multimedia Systems Conference (MMSys '15)}},
  ADDRESS = {Portland, OR, United States},
  YEAR = {2015},
  MONTH = Mar,
  DOI = {10.1145/2713168.2713196}
}
```
