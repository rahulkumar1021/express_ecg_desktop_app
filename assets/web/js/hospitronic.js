var canvas, ctx;
var printscal = 3.36;
var height = (100 * printscal);
var contextObjectlistIm = [];
var dataCounter = 0;

$(document).ready(function($) {
    canvas = document.getElementById("myCanvasGraph");
    ctx = canvas.getContext('2d');
    $("#myCanvasGraph").css("background-image", "url('bg_graph.png')");
    contextObjectlistIm = _initImage();
    setbackGround();
});

function generateEcgImage(ecgData) {
    var data = JSON.parse(ecgData);
    dataCounter = data.length + dataCounter;
    if (dataCounter <= 3400) {
        for (var i = 0; i < data.length; i++) {
            var b = data[i];
            var _12LeadObjectIm = JSON.stringify(data[i]).replace("]", "").replace("[", "").replace("\"", "").split(",");
            drowCanvasIm(_12LeadObjectIm, contextObjectlistIm, i);
        }
    } else if (dataCounter == 5000) {
        saveCanvas();
    }
}

function setbackGround() {
    ctx.font = "35px Verdana";
    ctx.fillStyle = '#000';
    ctx.fillText("Setting :- 25mm/Sec  10mm/mv.", 20, 1680);
    ctx.fillText("Device :- Medicodb Hospitronic V2.0.5 (M).", 1300, 1680);
}

function _initImage() {
    var leadName = ["I", "II", "III", "aVR", "aVL", "aVF", "V1", "V2", "V3", "V4", "V5", "V6", "II"];
    var contextObjectImgListLc = []
    var horizontal = 3
    var widthCan = canvas.width / horizontal;

    var fromtop = 10;
    var margin = (1 * printscal);
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    // debugger;
    var map = [{
            key: 1,
            opx: 2,
            fromtop: fromtop,
            end: (1 * widthCan)
        },
        {
            key: 2,
            opx: (1 * widthCan + margin),
            fromtop: fromtop,
            end: (2 * widthCan)
        },
        {
            key: 3,
            opx: (2 * widthCan + margin),
            fromtop: fromtop,
            end: (3 * widthCan)
        },

        {
            key: 1,
            opx: 2,
            fromtop: (fromtop + 1 * height),
            end: (1 * widthCan)
        },
        {
            key: 2,
            opx: (1 * widthCan + margin),
            fromtop: (fromtop + 1 * height),
            end: (2 * widthCan)
        },
        {
            key: 3,
            opx: (2 * widthCan + margin),
            fromtop: (fromtop + 1 * height),
            end: (3 * widthCan)
        },

        {
            key: 1,
            opx: 2,
            fromtop: (fromtop + 2 * height),
            end: (1 * widthCan)
        },
        {
            key: 2,
            opx: (1 * widthCan + margin),
            fromtop: (fromtop + 2 * height),
            end: (2 * widthCan)
        },
        {
            key: 3,
            opx: (2 * widthCan + margin),
            fromtop: (fromtop + 2 * height),
            end: (3 * widthCan)
        },

        {
            key: 1,
            opx: 2,
            fromtop: (fromtop + 3 * height) + 20,
            end: (1 * widthCan)
        },
        {
            key: 2,
            opx: (1 * widthCan + margin),
            fromtop: (fromtop + 3 * height) + 20,
            end: (2 * widthCan)
        },
        {
            key: 3,
            opx: (2 * widthCan + margin),
            fromtop: (fromtop + 3 * height) + 20,
            end: (3 * widthCan)
        },

        {
            key: 4,
            opx: 36 * printscal,
            fromtop: (fromtop + 4 * height),
            end: (canvas.width)
        },

    ];
    py = (4 * height + (55 * printscal))
    ctx.beginPath();
    //draw STD
    ctx.lineJoin = "round";
    ctx.strokeStyle = '#ff000';
    ctx.lineWidth = 3;
    /*ctx.moveTo(0*printscal, py);
    ctx.lineTo(5*printscal, py);*/
    ctx.moveTo(5 * printscal, py);
    ctx.lineTo(5 * printscal, py - (39 * printscal));
    ctx.lineTo(35 * printscal, py - (39 * printscal));
    ctx.lineTo(35 * printscal, py);
    /*ctx.lineTo(22*printscal, py);*/
    ctx.stroke();


    for (var i = 0; i < 12; i++) {
        var o = map[i];
        //contextObjectImgListLc.push(new module.exports.getContextObject(opx, widthCan, widthCan, height, 0, height * 0.8, opx, height * 0.65, 3, 5, 0, 1, leadName[i], fromtop, true, true));
        contextObjectImgListLc.push(new getContextObject(o.opx, o.end, widthCan, height, 0, height * 0.8, o.opx, height * 0.8, 3, 5, 0, 1, leadName[i], o.fromtop, true, true));
    }
    var o = map[12];
    contextObjectImgListLc.push(new getContextObject(o.opx, o.end, widthCan, height, 0, height * 0.8, o.opx, 1480, 3, 5, 0, 1, leadName[i], o.fromtop, true, true));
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

function saveCanvas() {
    var horizontal = 3
    var widthCan = canvas.width / horizontal;
    var margin = (15 * printscal);

    ctx.clearRect(0, 0, 3, 400 * printscal);

    ctx.clearRect((widthCan), 0, 5, 400 * printscal);
    ctx.clearRect((2 * widthCan), 0, 5, 400 * printscal);

    ctx.strokeStyle = '#000';
    ctx.lineWidth = 2;

    ctx.moveTo(0, 0);
    ctx.lineTo(0, height * 5.3);

    ctx.moveTo(0, 0);
    ctx.lineTo(3 * widthCan, 0);

    ctx.moveTo(3 * widthCan, height * 5.3);
    ctx.lineTo(3 * widthCan, 0);

    ctx.moveTo(0, 1700);
    ctx.lineTo(3 * widthCan, 1700);
    ctx.stroke();
    ctx.font = "35px Verdana";
    ctx.fillStyle = '#000';
    ctx.fillText("STD", 10 * printscal, py + 40);
    ECGGeneratedGraph.postMessage(canvas.toDataURL());
}
function drowCanvasIm(_12LeadObject, contextObjectlistIm, i) {
    if (_12LeadObject != null) {

        for (var i = 0; i < _12LeadObject.length; i++) {
            if (contextObjectlistIm[i].opx < contextObjectlistIm[i].end) {
                loopImage(contextObjectlistIm[i], parseFloat(_12LeadObject[i]), true);
            }
        }

        // contextObjectlistIm[12].w = contextObjectlistIm[12].w * 3;
        if (contextObjectlistIm[12].opx < contextObjectlistIm[12].end) {
            //debugger;
            loopImagelastlead(contextObjectlistIm[12], parseFloat(_12LeadObject[1]), true);
        }


    }
}

function loopImagelastlead(drow, pyObject, islastLead) {
    if (drow != undefined) {
        if (drow.newCon == true) {
            drow.px = drow.start
            drow.opx = drow.start
            drow.counter = drow.start;
            drow.newCon = false;
            drow.py = pyObject + drow.fromTop;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.font = "40px Verdana";
            ctx.fillStyle = '#000000';
            ctx.fillText(drow.name, 23, drow.fromTop + 30);
        } else {

            drow.px = drow.counter;
            drow.py = (pyObject * printscal) + drow.fromTop; //add data to float graph vertical  
            ctx.beginPath();
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.lineWidth = 2.5;
            ctx.moveTo(drow.opx, drow.opy);
            ctx.lineTo(drow.px, drow.py);
            ctx.strokeStyle = '#000000';
            ctx.stroke();
            drow.opx = drow.px;
            drow.opy = drow.py;
            //   drow.counter = drow.counter + (0.25 *printscal);
            drow.counter = drow.counter + 0.98;
            drow.currentsample++;
        }
    }

    return drow;
}

function loopImage(drow, pyObject, islastLead) {
    if (drow != undefined) {
        if (drow.newCon == true) {
            drow.px = drow.start
            drow.opx = drow.start
            drow.counter = drow.start;
            drow.newCon = false;
            drow.py = pyObject + drow.fromTop;
            ctx.font = "40px Verdana";
            ctx.strokeStyle = '#000000';
            ctx.fillText(drow.name, drow.start + 5, drow.fromTop + 30);

        } else {

            drow.px = drow.counter;
            drow.py = (pyObject * printscal) + drow.fromTop; //add data to float graph vertical  
            ctx.beginPath();
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.lineWidth = 2.5;
            ctx.moveTo(drow.opx, drow.opy);
            ctx.lineTo(drow.px, drow.py);
            ctx.strokeStyle = '#000000';
            ctx.stroke();
            drow.opx = drow.px;
            drow.opy = drow.py;
            // drow.counter = drow.counter + (0.25 *printscal);
            drow.counter = drow.counter + 0.98;
            drow.currentsample++;
        }
    }

    return drow;
}