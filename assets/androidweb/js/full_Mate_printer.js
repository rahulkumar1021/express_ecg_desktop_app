var canvas, ctx;
var printscal = 3.0;
var contextObjectlistIm = [];
var dataCounter = 0;

$(document).ready(function($) {
    canvas = document.getElementById("myCanvasGraph");
    ctx = canvas.getContext('2d');
    contextObjectlistIm = _initImage();
});


function savePageFimalImage_ECG_Strip(ecgData) {
    var data = JSON.parse(ecgData);
    dataCounter = data.length + dataCounter;
    if (dataCounter <= 3400) {
        for (var i = 0; i < data.length; i++) {
            var _12LeadObjectIm = JSON.stringify(data[i]).replace("]", "").replace("[", "").replace("\"", "").split(",");
            drowCanvasIm(_12LeadObjectIm, contextObjectlistIm, i);
        }
    } else if (dataCounter == 4800) {
        ctx.clearRect(0, 0, 10, 3400 * printscal);
        ECGStripGeneratedGraph.postMessage(canvas.toDataURL());
    }
}

var secondStart = 1000;

function _initImage() {
    var leadName = ["I", "II", "III", "aVR", "aVL", "aVF", "V1", "V2", "V3", "V4", "V5", "V6"];
    var contextObjectImgListLc = []
    var horizontal = 1
    var widthCan = canvas.width / horizontal;
    //var height = (270*printscal);
    var height = (220 * printscal);
    var fromtop = 300;
    var margin = (15 * printscal);
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    var firstWidth = widthCan / 2 - 50;
    var secondWidth = widthCan - 50;
    var map = [{
            key: 1,
            opx: 2,
            fromtop: 200,
            end: (1 * secondWidth)
        },
        {
            key: 1,
            opx: 2,
            fromtop: (fromtop + 1 * height),
            end: (1 * secondWidth)
        },
        {
            key: 1,
            opx: 2,
            fromtop: (fromtop + 2 * height),
            end: (1 * secondWidth)
        },
        {
            key: 1,
            opx: 2,
            fromtop: (fromtop + 3 * height),
            end: (1 * secondWidth)
        },
        {
            key: 1,
            opx: 2,
            fromtop: (fromtop + 4 * height),
            end: (1 * secondWidth)
        },
        {
            key: 1,
            opx: 2,
            fromtop: (fromtop + 5 * height),
            end: (1 * secondWidth)
        },
        {
            key: 1,
            opx: 2,
            fromtop: (fromtop + 6 * height),
            end: (1 * secondWidth)
        },
        {
            key: 1,
            opx: 2,
            fromtop: (fromtop + 7 * height),
            end: (1 * secondWidth)
        },
        {
            key: 1,
            opx: 2,
            fromtop: (fromtop + 8 * height),
            end: (1 * secondWidth)
        },
        {
            key: 1,
            opx: 2,
            fromtop: (fromtop + 9 * height),
            end: (1 * secondWidth)
        },
        {
            key: 1,
            opx: 2,
            fromtop: (fromtop + 10 * height),
            end: (1 * secondWidth)
        },
        {
            key: 1,
            opx: 2,
            fromtop: (fromtop + 11 * height),
            end: (1 * secondWidth)
        },
    ];
    py = (10 * height + (380 * printscal))
    for (var i = 0; i < 12; i++) {
        var o = map[i];
        contextObjectImgListLc.push(new getContextObject(o.opx, o.end, widthCan, height, 0, height * 0.8, o.opx, height * 0.65, 3, 5, 0, 1, leadName[i], o.fromtop, true, true));
    }
    return contextObjectImgListLc;
}


function getContextObject(start, end, width, height, px, py, opx, opy, speed, scanBarWidth, counter, currentsample, name, fromTop, newCon, isstart) {
    this.start = start;
    this.end = end;
    this.w = width;
    this.h = height;
    this.px = px;
    this.py = py;
    this.opx = opx;
    this.opy = opy;
    this.speed = speed;
    this.scanBarWidth = scanBarWidth;
    this.counter = counter;
    this.currentsample = currentsample;
    this.name = name;
    this.fromTop = fromTop;
    this.newCon = newCon;
    this.isstart = isstart
}


function drowCanvasIm(_12LeadObject, contextObjectlistIm, i) {
    if (_12LeadObject != null) {

        for (var i = 0; i < _12LeadObject.length; i++) {
            if (contextObjectlistIm[i].opx < contextObjectlistIm[i].end) {
                loopImage(contextObjectlistIm[i], parseFloat(_12LeadObject[i]), true);
            }
        }



    }
}

function loopImage(drow, pyObject, islastLead) {



    if (drow != undefined) {
        if (drow.newCon == true) {
            drow.px = drow.start
            drow.opx = drow.start
            drow.counter = drow.start;
            drow.newCon = false;
            drow.py = pyObject + drow.fromTop;
            ctx.beginPath();
            ctx.lineJoin = "round";
            ctx.font = "120px Verdana bold";
            ctx.fillStyle = '#000';
            ctx.fillText(drow.name, drow.start + 5, drow.fromTop + 50);
        } else {
            drow.px = drow.counter;
            drow.py = (pyObject * printscal) + drow.fromTop; //add data to float graph vertical                        

            ctx.beginPath();
            ctx.moveTo(drow.opx, drow.opy);
            ctx.lineWidth = 8;
            ctx.lineTo(drow.px, drow.py);
            if (drow.opx == secondStart) {
                ctx.strokeStyle = '#FFF';
            } else {
                ctx.strokeStyle = '#000';
            }

            ctx.stroke();
            drow.opx = drow.px;
            drow.opy = drow.py;
            if (drow.opx > drow.end) {
                console.log("i am end")
                return false;
            } else {
                drow.counter = drow.counter + (0.45 * printscal);
            }
            drow.currentsample++;
        }
    }

    return drow;
}