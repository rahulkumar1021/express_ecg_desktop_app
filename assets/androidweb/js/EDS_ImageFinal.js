		var canvas , ctx,canvasforimg,ctximg;
		var printscal=3.36;
		//  var divideparam=7; //old
		var divideparam=12;//change by anisha ma'am on 30/06/2020
            var minusparam=120;
            var addparam=50;
		var height = (100*printscal);
		 $(document).ready(function($) {
		        var ankitdata="";
				canvas=document.createElement("canvas");
				canvas.width=3390;
				canvas.height=1700;
				ctx=canvas.getContext('2d');
				canvasforimg=document.createElement("canvas");
				canvasforimg.width=3390;
                canvasforimg.height=1700;

				ctximg=canvasforimg.getContext('2d');
				//ankitdata=array60;
				var hashes = window.location.href.slice(window.location.href.indexOf('?') + 1).split('&');

                    for(var i = 0; i < hashes.length; i++)
                    {

                         ankitdata=hashes[i].split('=')[1];
                    }

			savecanvas(function(data){

				$('#base64Img').attr('src',data);

				Android.onButtonClick(data);
			},ankitdata);

			//saveimage1();
		});


function setbackGround(callback) {
			 var img = new Image();
			img.src = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAADToAAAajBAMAAACBuGitAAAABGdBTUEAALGPC/xhBQAAAAFzUkdCAK7OHOkAAAAqUExURdPT0////5mZmZKSkrq6uvb29qioqM3Nzerq6t3d3VFRUWFhYXZ2doWFhci3Fy4AAAABdFJOUwRHixx/AAAgAElEQVR42u3dTY9bV5rYcX2FUopVJDCzODd6KSGrRjaZ7FSg2270ioZLsoBkUYU2rcasqmCJNmY2JaglGZgNBb8RyCewO5ukMQO4e3Y9L+l0FrMYDDDIfJe4o8ND9iWrREp1bx3W+XEa6QNJPyIJ5j5/173Xj65d8/Hx8fHxye7z2/56n5/+CgAAoFnwWwC4dndrvc+/+xEAAC2CAABFAnUCAHUCAHUCAMAIAgB1AgB1AgB1AgBAnQBAnQBAnQBAnUwUAFAnAFAnAADMLECdDAgAUCcAUCcAAIwgAHhtnbr9n8TTbv+dePqgP46nL/qn9YsLAIDl4NGFggAARYJUp52qGrw6PaluxF/br/ZeHTpVdVi/uAAAaAMEACgSLKnTy7kvu7PKxQXkB/aAKwMCABQJXnNn73jdWx8AAFwsCABQJPBWBADkDTwrB8oE6gQA6gQA6gQAgBEEAOoEAOoEAOoEAIA6AYA6AYA6AYA6mSgAoE4AoE4AAJhZgDoZEACgTgCQXZ06n7wXT720tO9+Wtr39N1B/eICAKANEIDCQBf44zpZxAkAtsACgC2wAACsBAIAFAlSnXrDj+Npdzj9Cevp8DieHg8XllgCwMWBnwNnggAARQJvRQBA3sCzcqBMoE4AoE4AoE4AABhBAKBOAKBOAKBOAACoEwCoEwCoEwCok4kCAOoEAOoEAICZBaiTAQEA6gQA2dWpM/o0nnqj43jaHY3j6floUL+4AABoAwQAKBLYAgsAtsACwIWDrbcFtsACgC2wALARW2C3hw/j6dlw+ruPh+P6xQUAQBsgAECRwFsRAJA38KwcKBOoEwCoEwCoEwAARhAAqBMAqBMAqBMAAOoEAOoEAOoEAOpkogCAOgGAOgEAYGYB6mRAAIA6AUB2dZrt4OumVX290Wk8nbvEEgCA5kBoETwCgGzA3J69W/H0pLodT2lp39bRsjVhQNugA2woqN4CBOBscBe4usAWWACwBRYAct4Ce5R28FVpaV8K3ONb4/rFBQB/+JwADYMAAEUCb0UAQN7As3KgTKBOAKBOAKBOAAAYQQCgTgCgTgCgTgAAqBMAqBMAqBMAqJOJAgDqBADqBACAmQWokwEBAOoEAOoEAIARBABn1unPJut9/tv/AgAAAICGwbXvvv/++19/993K//U9AAAAAFwU+PV3y/8Pd/YAwJ09APDcCQAAIwgA1AkA1AkA1AkAAHUCAHUCAHUCAHUyUQBAnQBAnQAAMLMAdTIgAECdAECdAAAwggBAnQBAnQBgE+s0+TIeOpNxPPUmg3h6MFm8uAAAaAEEACgSpDptV7fi6f3qdjydVDfj6ai6W7+4AGATwZONAwEAigSpTterKnbtZXUj/tp+dSfGrKpC/eICAKAp0J0DoSBwCAAJpDrtpq+4N/2KH/7UR+lrj+sXFwAAbYBwLjgEgCsKZs+dOtNbglsHW4unweJtcwAAWgABAIoE3tkDgLyBN7mAMoE6AYA6AYA6AQBgBAGAOgGAOgGAOgEAoE4AoE4AoE4AoE4mCgCoEwCoEwAAZhagTp+P46EzOY2nblra1/tm8eICgB8+D4CGQQCAIoEtsACQNwgAUCTY2C2wXQAoAwQAKBLYAgsAm7wFFgCuKpg9dzoYLJw6aWnf7DS7bQ4AQAsgAECRwDt7AJA38CYXUCZQJwBQJwBQJwAAjCAAUCcAUCcAUCcAANQJANQJANQJANTJRAEAdQIAdQIAwMwC1OnFdFVfJ526LwbptHhxAQDQAggAUCRYsgX23tzSvuniiXOXWAIA0BwIAFAkWG0LrM2dAGALLADYAgsAQP3yvWxwBACtgtlzpw9P0/2/Qbr/N/2l7i8Wb5sDANACCABQJPDOHgDkDbzJBZQJ1AkA1AkA1AkAACMIANQJANQJANQJAAB1AgB1AgB1AgB1MlEAQJ0AQJ0AADCzAHXyL0QCgH8bFwCy+7dxLZMBAJuMzgFW7gBbl7PJyCJOALAFFgDy2wLrLzEAAH+DBgDk9zdo+AvgAMDfPggA+f3tg6t+vGcFAK0Cb3IBZQJ1AgB1AgB1AgDACAIAdQIAdQIAdQIAQJ0AQJ0AQJ0AQJ1MFABQJwBQJwAAzCxAnQwIAFAnAFAnAACMIAA4s07f+vj4+Pj45Pa5dvNgvc9/+TsAAFoE/wwARQJ39gDAnT0A8NwJAAAjCADUCQDUCQDUCQAAdQIAdQIAdQIAdTJRAECdAECdAAAwswB1MiAAQJ0AQJ0AADCCAOD1deqkXztYchosXlwAALQAAgAUCVKddqsb8XSvuhNPL6uP4mm/Oq5fXBsDDgFgk0EAgCJBqtP1qhpMv+JG+or4pzpVFeoXFwAATYHuHAgFgUMASCDVabu6FU/vV7fj6aS6GU9H1d36xQUAmwieXADoNA7m/68UAKBIMHvuNPkyHrqTcTz1JtO7gw8mi7fNAWADQWfjQAAKAx2gVqcVP96zAoBWgTe5gDKBOgGAOgGAOgEAYAQBgDoBgDoBgDoBAKBOAKBOAKBOAKBOJgoAqBMAqBMAAGYWoE4GBACoEwBkV6fdtG5iu3oYT8/SuomTaly/uIAFsA8AFw8CABQJUp121l1iuYHgEAA2D4R8wXUAaA4s2QI7v7RvL55WXmL5xqDafNA5ugCwAwB/DEK+YBsAmgOpTp2vH8VTdzT9oas3Oo2n+58N6hcX0AjYAoA/BiFf0AEuAGwBy4G3IgAgb+BZOVAmUCcAUCcAUCcAAIwgAFAnAFAnAFAnAADUCQDUCQDUCQDUyUQBAHUCAHUCAMDMAtTJgAAAdQKA7OrUO/o4npYt7Xt8a1y/uAAAaAMEACgSrLwF1uZOoDFwHTgH2A0KFL4FdtkCyP25pX1LRtBVBxUAZAACABQJZltgR5/G07Klfc9Hg/rFdT64DzTx/61AgSAAQAnAFlgA2DDgWTlQJlAnAFAnAFAnAACMIABQJwBQJwBQJwAA1AkA1AkA1AkA1MlEAQB1AgB1AgDAzALUyYAAAHUCgOzq1BumHXzDtLRvmJb2Dcf1iwsAgDZAAIAigS2wAJA3CABQJFhSpydzX7a3ysXVINgCgNJBAIAiwZItsL3RcTztpvV95y6xBACgORAAoEjgrQgAyBt4Vg6UCdQJANQJANQJAAAjCADUCQDUCQDUCQAAdQIAdQIAdQIAdTJRAECdAECdAAAwswB1MiAAQJ0AQJ0AADCCAODMOv3m/6z3+d0vAQAAAKBhcO3vh+t9/vyvAQAAAKBh4M4eALizBwCeOwEAYAQBgDoBgDoBgDoBAKBOAKBOAKBOAKBOJgoAqBMAqBMAAGYWoE4GBACoEwCoEwAARhAAqBMAqBMAbGCduv2fxNNu/514+qB/HE9f9E/rFxcAAG2AAABFglSnnaoavDq9rG7EX9uv7rw6dKrqsH5xAQnsAUBzIABAkWBJnZ6se3EBANAcCABQJHBnD3gzMAZaAgEAigTeigCAvIFn5UCZQJ0AQJ0AQJ0AADCCAECdAECdAECdAABQJwBQJwBQJwBQJxMFANQJANQJAAAzC1AnAwIA1AkAsquTLQgAYAssAOS8BdaqMwCwZw8ActmzZ000ANhRDgD57Sh3cwUA3NkDgPzu7K38EOtHAAC0CDwrB8oE6gQA6gQA6gQAgBEEAOoEAOoEAOoEAIA6AYA6AYA6AYA6mSgAoE4AoE4AAJhZgDoZEACgTgCQXZ26/ffiqdd/FE/3++N4evrukn/VHQCuChhkDAIAFAlsgQUAW2ABYOO2wN5Z5eICAKA5EACgSDC7s/fjn8fT7nD6E9bT4XE8ffWzxXslc+CdRkAPAIB0+QJAWcBbEQCQN/CsHCgTqBMAqBMAqBMAAEYQAKgTAKgTAKgTAADqBADqBADqBADqZKIAgDoBgDoBAGBmAepkQACAOgFAdnXqjD6Np97oOJ52R+N4ej4a1C8uIJ7uA0CTIABAkcAWWACwBRYAbIEFAGA9YDcoUPgW2N7w43jaHj6Mp2fD6e8+Ho7rFxcAAG2AAABFAm9FAEDewLNyoEygTgCgTgCgTgAAGEEAoE4AoE4AoE4AAKgTAKgTAKgTAKiTiQIA6gQA6gQAgJkFqJMBAQDqBADqBACAEQQAZ9bpX0brff7ibwAAAIALB/8A/NHn2ne/Xu/zPQAAAAA0DdzZAwB39gDAcycAAIwgAFAnAFAnAFAnAADUCQDUCQDUCQDUyUQBAHUCAHUCAMDMAtTJgAAAdQIAdQIAwAgCAHUCAHUCgA2sU+frR/HUHY3jqTc6jaf7nw3qFxcAAG2AAABFglSn7epWPD2pbsfTSbUXT0fV3frFBQBAGyAAwNUHO4sg1el6VcWavaxuxF/br+7ErFVVqF9cFw4OAQBYBAEAigSpTr0UuO3qYTx9lQK3X43rFxcAAG2AAABFAm9FAEDewLNyoEygTgCgTgCgTgAAGEEAoE4AoE4AoE4AAKgTAKgTAKgTAKiTiQIA6gQA6gQAgJkFqJMBAQDqBAD51WnyZTx0J+N46k2mS/seTBYvLmAKBgDQHAgAUCRYsgX2/bmlfTfj6dwllmuDJwAArAoCABQJMtoCCwDAErDSXs1uluAQAN4cpDrtpq/YmX7FD3/qMH3tcf3iegtwDwCAVUEAgCLB7LlTZ2vxdJBOg8Xb5m8BDgAAWBEEACgSeGcPAPIG3uQCygTqBADqBADqBACAEQQA6gQA6gQA6gQAgDoBgDoBgDoBgDqZKACgTgCgTgAAmFmAOqUdfJ20BrW72hJLAACaAwEAigSXsgUWAICVQQCAIoEtsJsEukCBIADAlQNvuAV2fmnfR+lrj+sXFwAAbYAAAEWC2XOng0E6bS2cOgeLt80BAGgBBAAoEnhnDwDyBt7kAsoE6gQA6gQA6gQAgBEEAOoEAOoEAOoEAIA6AYA6AYA6AYA6mSgAoE4AoE4AAJhZgDq9mK7q66RT98UgnRYvLgAAWgABAIoES7bA3ptb2jddPHHuEksAAJoDAQCKBKttgbW5EwBsgQWANoEtsABgC+wq4AgAWgWz504fnqb7f4N0/2/6S91fLN42BwCgBRAyAR0AaBV4Zw8A8gbe5ALKBOoEAOoEAOoEAIARBADqBADqBADqBACAOgGAOgGAOgGAOpkoAKBOAKBOAACYWYA6GRAAoE4AoE4AABhBAHBmnb718fHx8fHJ7XPtcM3U/ek/AQAAAEDDwJ09AHBnDwAyvLOnTgCgTgCgTgAAGEEAoE4AoE4AoE4AAKgTAKgTAKgTAKiTiQIA6gQA6gQAgJkFqJMBAQDqBADZ1elgsHDqHGwtnGYXFwAALYAAAEWCVKfd6kY83avuxNPL6qN42q+O6xcXAABtgAAARYJUp+tVNZh+xY30FfFPdaoq1C+uSwZdACgDBAAoEqQ6bVe34un96nY8nVQ34+moulu/uAAAaAMEACgSzJ47fT6e3hKcnMZTdzK9E9j7ZvG2OQAALYAAAEUC7+wBQN7Am1xAmUCdAECdAECdAAAwggBAnQBAnQBAnQAAUCcAUCcAUCcAUCcTBQDUCQDUCQAAMwtQp85gekoL+man2W/OLi4AAFoAAQCKBLbAAoAtsED+4LA4sLFbYAHgDGALLHCZ4BC4IGALLADYAgv88HkC5AVmz50mX05v/y1Z2vdgsnjbHACAFkAArh7oAa8H3tkDgLyBN7mAMoE6AYA6AYA6AQBgBAGAOgGAOgGAOgEAoE4AoE4AoE4AoE4mCgCoEwCoEwAAZhagTgYEAKgTAGRXp9kOvg+qh/H0LK2bOHeJZZvgKwAoDAQAKBKkOu2su4gTWAIO3xpcB4A/BgEA2gQ5b4GdX9q3F//fd+4SSwAAmgMBANoEW7mAVKfO19MdfN3ROJ56o+n6vgefLdw2BwCgDRAAoEjgrQgAyBt4Vg6UCdQJANQJANQJAAAjCADUCQDUCQDUCQAAdQIAdQIAdQIAdTJRAECdAECdAAAwswB1MiAAQJ0AILs69Y6m6ya2l+xoPbk1rl9cAAC0AQIAFAlW3gL79vtNiwT2mwJbtsACwBuAuTotLu3bT0v7lg5q4PVgG3hb0Dm6AqB6CxDyBTuvAXcB4M3BbAvs6FE8LVvad380qF9cAAC0AQJwYeA5sEHAWxEAkDfwrBwoE6gTAKgTAKgTAABGEACoEwCoEwCoEwAA6gQA6gQA6gQA6mSiAIA6AYA6AQBgZgHqZEAAgDoBgDoBAGAEAcCZdfrN79f7n9/9EgAAAAAuBvzvs/7n2m/7631++isAAAAAaBi4swcA7uwBgOdOAAAYQQCgTgCgTgCgTgAAqBMAqBMAqBMAqJOJAgDqBADqBACAmQWokwEBAOoEAOoEAIARBADqBADqBAAbWKfe8ON42h2+F09Ph8fx9Hg4rl9cAAC0AQIAFAlSnXaqavDq9LK6EX9tv7rz6tCpqsP6xQUAQBsgAECRYEmdnsx92d4qFxcAAM2BAABFgK0aSHXqfDL98avXfxRP9/vTH7+evjuoX1wAALQBArDp4FPgTYC3IgAgb+BZOVAmUCcAUCcAUCcAAIwgAFAnAFAnAFAnAADUCQDUCQDUCQDUyUQBAHUCAHUCAMDMAtTJgAAAdQKA7OrU7f8knnb778TTB/3jePqif1q/uAAAaAMEACgS2AILAM2BvQsAAQCKBLbAAoAtsACQH1hyZ2/Z0r5zb0wAANAcCECmYBdoFHgrAgDyBp6VA2UCdQIAdQIAdQIAwAgCAHUCAHUCAHUCAECdAECdAECdAECdTBQAUCcAUCcAAMwsQJ0MCABQJwDIrk4WcQKALbAAkPMWWKvOAMCevYaBhajA68BrdpRfxIplAADsKJdk4O23wLq5AgDu7AFALnf2Vn6I9SMAAFoEnpUDZQJ1AgB1AgB1AgDACAIAdQIAdQIAdQIAQJ0AQJ0AQJ0AQJ1MFABQJwBQJwAAzCxAnQwIAFAnAMiuTt3+e/HU6z+Kp/v9cTw9XfavugMA0DwIAJA3+KIZYAssANgCCwAZ79lbvs/xzioXFwAAzYEAAEWC2Z29H/88nnaHaWnf8DievvrZ4o0JAGgQPAXqtz4AoCjgrQgAyBt4Vg6UCdQJANQJANQJAAAjCADUCQDUCQDUCQAAdQIAdQIAdQIAdTJRAECdAECdAAAwswB1MiAAQJ0AQJ0AADCCAODMOv22v97np78CAAAAgIbBtd/8fr3P734JAAAAAA2DP9zZG3TW+M8fbkwAANAaCABwpcEPn8HWVmfhvzx3AgDPnQDAWxEAABhBAKBOAKBOAKBOAACoEwCoEwCoEwCok4kCAOoEAOoEAICZBaiTAQEA6gQA6gQAgBEEAK+tU2f0aTx1R8fxtDs6jafno0H94gIAoA0QAKBIkOq0U1Xxzz+pbsRf26/2Iqyqw/rFlSfYAtYBt4H8QQCAIsGSOr2cG3J3VmkHAADNgQAARYJUp97w43jaHj6Mp2fD6e8+Ho7rFxcAAG2AAABFAm9FAEDewLNyoEygTgCgTgCgTgAAGEEAoE4AoE4AoE4AAKgTAKgTAKgTAKiTiQIA6gQA6gQAgJkFqJMBAQDqBADZ1akzehRP3dE4nnppad/9ZUssAQBoHgQAKBKkOm1Xt+JptrTvJC3tO6ru1i8uALg0sFMSCABQJEh1ur7uEksAuDRgCywAzMD1qwlmW2BT4LartLQvBe6kGtcvLgAA2gABANYHX20+8FYEAOQNPCsHygTqBADqBADqBACAEQQA6gQA6gQA6gQAgDoBgDoBgDoBgDqZKACgTgCgTgAAmFmAOhkQAKBOAJBdnTqTL+OpOxnHU28yXdr3YLJwcQEA0AYIAFAkWG0L7Na6mzuBTQM3gVxBAIAiwcpbYEP94gKAqwNyXn0bgEsDXeASQarTbvqKnelX/PCnDtPXHtcvLgAA2gABaAfcmwN3gTPBXlvAWxEAkDfwrBwoE6gTAKgTAKgTAABGEACoEwCoEwCoEwAA6gQA6gQA6gQA6mSiAIA6AYA6AQBgZgHqZEAAgDoBQH51Sjv4OmlVX3cyiKclSywBAGgDBAAoEizZAvv+ukssAQBoDgQAKBLYArtJoAsUCAIAXDnwhltg59cCfpS+9rh+cQEA0AYIAFAkmD13Ohik09bCqXOweNscAIAWQACAIoF39gAgb+BNLqBMoE4AoE4AoE4AABhBAKBOAKBOAKBOAACoEwCoEwCoEwCok4kCAOoEAOoEAICZBaiTAQEA6gQA2dTpsLPe50//CQAAoFHwJwDQufatj4+Pj49Pbh939gDAnT0A8NwJAAAjCADUCQDUCQDUCQAAdQIAdQIAdQIAdTJRAECdAECdAAAwswB1MiAAQJ0AQJ0AADCCAECdAECdAGAT6/TiNJ0G8dB5Mf2l7ovFiwsAgBZAAIAiQarTdnUrnu5Vd+LpZfVRPB1Vd+sXFwBkBU6uKggFgWMASCDV6XpVDaZj4Ub8tf3pn+pWVahfXFcVHAFNg8NGwP5VBaEgEAAggVSn3XX/0W/3iv7jqx9U/OzkZyc/OwEZ/ew0u+vXmbtNOFjltnnmYAsANhkEACgSeGcPAPIG3uQCygTqBADqBADqBACAEQQA6gQA6gQA6gQAgDoBgDoBgDoBgDqZKACgTgCgTgAAmFmAOn04WDh1frG1cJpdXEDD4AUAzF++AFAUmNtkNF2GtGyZzP5s8cSPAABoEQQAKBKstgW2s+7K1U5Ba2MBoFFgNyhQ+BbY2Q6+96vb8XRS3Yync5dYZg4+AoBNBgEAigSz506fpx186dT9Znon8MNvFm+bAwDQAggAUCTwzh4A5A28yQWUCdQJANQJANQJAAAjCADUCQDUCQDUCQAAdQIAdQIAdQIAdTJRAECdAECdAAAwswB1Ohik09bCqXOweHEBANACCABQJLAFFgBsgQUAW2CBKwYsdW0c2A0KvCU43ExQwBZYANhoEACgSDB77jT5cnpLcJKW9k2mdwIfTBZvmwMA0AIIAFAk8M4eAOQNvMkFlAnUCQDUCQDUCQAAIwgA1AkA1AkA1AkAAHUCAHUCAHUCAHUyUQBAnQBAnQAAMLMAdTIgAECdACC7Os128G3PLe2b/u65SyyLBDvApoK9xsHDCwUBAIoEtsACwNxOygxBAC4NdIFLBEu2wD6ZW9o3/afGc5dYAgBwLui8DQjAW4Obbwi2gEsEqU6dtIOvOxnHUy+t71uyxBIAgDZAAIAigbciACBv4Fk5UCZQJwBQJwBQJwAAjCAAUCcAUCcAUCcAANQJANQJANQJANTJRAEAdQIAdQIAwMwC1MmAAAB1AgB1AgDACAKAM+v03a/X+3wPAAAAAE2Da/8yWu/zl/8AAADQKPgLABi5swcA7uwBgOdOAAAYQQCgTgCgTgCgTgAAqBMAqBMAqBMAqJOJAgDqBADqBACAmQWokwEBAOoEAOoEAIARBADqBADqBAAbWKfe8ON42h4+jKdnw+nvPh6O6xcXAABtgAAARYJUp52qGrw6vaxuxF/br+68OnSq6rB+cQEA0AYIQGHgOrBQp3h6Mvdle+deXAAANA7CEnAbAK48SHXqjD6Np+7oOJ52R6fx9Hw0qF9cAAC0AQLQDugBeQFvRQBA3sCzcqBMoE4AoE4AoE4AABhBAKBOAKBOAKBOAACoEwCoEwCoEwCok4kCAOoEAOoEAICZBaiTAQEA6gQA2dVptoNvd/hePD0dHsfTuUssAQBoDgQAyAdstwdsgQUAW2ABID+wpE6rL7EEAKBxEACgSDDbAvtJ2sH3yaPpD33vTn/8ev7uoH5xXQi4DwDA+SAAQJHAWxEAkDfwrBwoE6gTAKgTAKgTAABGEACoEwCoEwCoEwAA6gQA6gQA6gQA6mSiAIA6AYA6AQBgZgHqZEAAgDoBQHZ16v74J/G0O3wnnj5IS/u++Nlp/eICAKANEACgSGALLADYAgvkD/aKA7bAAoAtsACQ8RbYbn/6l3D0+mlpX38cT0/7izcmAOCKgC+yBgEAigTeigCAvIFn5UCZQJ0AQJ0AQJ0AADCCAECdAECdAECdAABQJwBQJwBQJwBQJxMFANQJANQJAAAzC1AnAwIA1AkAsqtTt5928PXT0r7+cTwt/VfdAQBoHgQAKBLYswc0CF4Cbw/sBgVsgTUggAsGGn4BwG5QoPgtsG6uAIA7ewCQ2529lR9i/QgAgBaBZ+VAmUCdAECdAECdAAAwggBAnQBAnQBAnQAAUCcAUCcAUCcAUCcTBQDUCQDUCQAAMwtQJwMCANQJANQJAAAjCADOrNPf3zoarvOfP/9rAAAAALgQcPZvXvvbf1vv86//HQAAAAAaBu7sAYA7ewDguRMAAEYQAKgTAKgTAKgTAADqBADqBADqBADqZKIAgDoBgDoBAGBmAepkQACAOgGAOgEAYAQBgDoBgDoBwAbWqfPJp/HU6z+Kp/v9cTw9f3dQv7gAAGgDBAAoEqQ67VRV/PNPqhvx1/arvQir6rB+cQEA0AYIAFAkWFKnl3NfdmeViwsAgOZAAIAiQapTb/hxPO0O34unp8PjeHo8HNcvLgAA2gABAIoE3ooAgLyBZ+VAmUCdAECdAECdAAAwggBAnQBAnQBAnQAAUCcAUCcAUCcAUCcTBQDUCQDUCQAAMwtQJwMCANQJALKrU2eUdvCNjuNpdzSOp+ejQf3iAoDiwOllgAAARQJbYAHAFtgWwRawDrhdMLAFFgBsgQWAjdgCuz18GE/PhtPfPXeJJQAAzYEAAEUCb0UAQN7As3KgTKBOAKBOAKBOAAAYQQCgTgCgTgCgTgAAqBMAqBMAqBMAqJOJAgDqBADqBACAmQWokwEBAOoEANnVqTN6FE/dtByzl5b23V+2xBIAgOZBAIAiwdyevVvxNFvadzJd2re1dE3YxoG7ALB5IOQBOkcA0CqwBRYAbIEFgEsG18/bAns0Ddx2lZb2pcCd3BrXLy4AANoAAQCKBN6KAEqoBiIAACAASURBVIC8gWflQJlAnQBAnQBAnQAAMIIAQJ0AQJ0AQJ0AAFAnAFAnAFAnAFAnEwUA1AkA1AkAADMLUCcDAgDUCQDyq9PXX8bDsqV9Dz5bvLiAfMFnwNUBAQA2DnQuAKQ6bZ+7MfJocYklAABtgABcGuisDG4CFw5Sna6/ZmlfqF9cANAWOCwaBOAKgy5wJkh12k1f8UFa2vdVCtx+dVy/uIB8wUvgCoEAACWBHVtgAWAzgGflQJlAnQBAnQBAnQAAMIIAQJ0AQJ0AQJ0AAFAnAFAnAFAnAFAnEwUA1AkA1AkAADMLUCcDAgDUCQDUCQAAIwgAzqzT3ov1Pn/1jwAAAADQMLj2rY+Pj4+PT24fd/YAwJ09APDcCQAAIwgA1AkA1AkA1AkAAHUCAHUCAHUCAHUyUQBAnQBAnQAAMLMAdTIgAECdAECdAAAwggBAnQBAnQBgE+v0+TgeOpPTeOpOBvHU+2bx4gIAoAUQAKBIkOq0Xd2Kp/er2/F0Ut2Mp6Pqbv3iAgCgDRAAoEiQ6nS9qmLXXlY34q/tV3dizKoq1C+uSwZdACgDBAAoEqQ67aavuDf9ih/+1Efpa4/rFxcAAG2AAABFgtlzpw+ntwS3DqanzsHWwml22xwAgBZAAIAigXf2ACBv4E0uoEygTgCgTgCgTgAAGEEAoE4AoE4AoE4AAKgTAKgTAKgTAKiTiQIA6gQA6gQAgJkFqNOL6aq+zovBwqn7YvHiAgCgBRAAoEiwZAvsbPHESVo8ce4SSwAAmgMBAIoEq22BtbkTAGyBBYBL2gK7mLqXc6k7rl9cQCPgdf/IARQHAgAUCZY8d9qau024tcptcwAAmgMBAIoE3tkDgLyBN7mAMoE6AYA6AYA6AQBgBAGAOgGAOgGAOgEAoE4AoE4AoE4AoE4mCgCoEwCoEwAAZhagTh+e+y9P/WLx4gIAoAUQAKBIMLfJaLoMadnKnf1lO3oAAGgeBAAoEtgCCwC2wAJAxltg53fw3Y6nlf8CAAAAmgIBAIoES//2wempu+pfngYAQFMgAECRwDt7AJA38CYXUCZQJwBQJwBQJwAAjCAAUCcAUCcAUCcAANQJANQJANQJANTJRAEAdQIAdQIAwMwC1OlgkE5bC6fOweLFBQBACyAAQJHAFlgAsAUWADZ1C2xn3SWWQCPABtUSgd2gwNUDhyuAJVtg359b2nczns5dYgkAQHMgAECRYPbcafLl9JbgJC3tm0zvBD6YLN42BwCgBRAAoEjgnT0AyBt4kwsoE6gTAKgTAKgTAABGEACoEwCoEwCoEwAA6gQA6gQA6gQA6mSiAIA6AYA6AQBgZgHqZEAAgDoBgDoBAGAEAcCZdfr2u2+/X+c/3wIAAABA0+Daf/r8xTfr/Oev/hEAAAAAGgbu7AGAO3sA4LkTAABGEACoEwCoEwCoEwAA6gQA6gQA6gQA6mSiAIA6AYA6AQBgZgHqZEAAgDoBgDoBAGAEAYA6AYA6AcAG1qlX3Y6n7ephPD2rpr97Uo3rFxcAAG2AAABvA/Y3FaQ6Xa+qwavTy+pG+oo7rw6dqjqsX1wAALQBAgAUCVKdtqtb8fQkNeyk2ounKkUvXVwA8If/PTsCGgYBuHpgH3g9SHXqfP0onrqj6Q9dvdFpPN3/bFC/uAAAaAMEoFEwAjIF3ooAgLyBZ+VAmUCdAECdAECdAAAwggBAnQBAnQBAnQAAUCcAUCcAUCcAUCcTBQDUCQDUCQAAMwtQJwMCANQJALKrU2/4cTxtD9PSvuH0dx8Px/WLCwCANkAAgCJBqtPOukssAQBoA4SSgYWoBYMldVq2tO/ciwu4WLAFAMsne+PgFgBkA2ZbYEefxlN3dBxPu2lp3/PRoH5xAQDQBggAUCTwVgQA5A08KwfKBOoEAOoEAOoEAIARBADqBADqBADqBACAOgGAOgGAOgGAOpkoAKBOAKBOAACYWYA6GRAAoE4AkF2dLOIEAFtggbbAMfA6YAssANgCCwD5gaVbYGdftuJ+UwB4S7AFbK2x1BUArj5YsgW2N3oUT7uj6Y9f5y6xBIAzwTHwtiAAQJHAWxEAkDfwrBwoE6gTAKgTAKgTAABGEACoEwCoEwCoEwAA6gQA6gQA6gQA6mSiAIA6AYA6AQBgZgHqZEAAgDoBQHZ16v745/G0O3wnnj5IS/u++tlp/eK6HPAUAAoDAQCKBLbAAoAtsABgCywAAOuBAABFgtmdvf578dTrT1d93u+Ppz+S9QcLNyYAAGgBBAAoEngrAgDyBp6VA2UCdQIAdQIAdQIAwAgCAHUCAHUCAHUCAECdAECdAECdAECdTBQAUCcAUCcAAMwsQJ0MCABQJwBQJwAAjCAAOLNO//M/rvf5zwAAAADQNLj2P/79Wp/qPwAAAABAw6ByZw8A3NkDAM+dAAAwggBAnQBAnQBAnQAAUCcAUCcAUCcAUCcTBQDUCQDUCQAAMwtQJwMCANQJANQJAAAjCADUCQDUCQA2sE7d/k/iabf/Tjx90B/H0xf90/rFBQDAcvDoQkEAgCJBqtNOVQ1enZ5UN+Kv7Vd7rw6dqjqsX1wAALQBAgAUCZbU6eXcl91Z5eIC8gN7wJUBAQCKBK+5s3e87q0PAAAuFgQAKBJ4KwIA8gaelQNlAnUCAHUCAHUCAMAIAgB1AgB1AgB1AgBAnQBAnQBAnQBAnUwUAFAnAFAnAADMLECdDAgAUCcAyK5OnU/ei6deWtp3Py3te/ruoH5xAQDQBghAYaAL/HGdLOIEAFtgAcAWWAAAVgIBAIoEqU694cfxtDuc/oT1dHgcT4+HC0ssAeDiwM+BM0EAgCKBtyIAIG/gWTlQJlAnAFAnAFAnAACMIABQJwBQJwBQJwAA1AkA1AkA1AkA1MlEAQB1AgB1AgDAzALUyYAAAHUCgOzq1Bl9Gk+90XE87Y7G8fR8NKhfXAAAtAECABQJbIEFAFtgAeDCwdbbAltgAcAWWADYiC2w28OH8fRsOP3dx8Nx/eICAKANEACgSOCtCADIG3hWDpQJ1AkA1AkA1AkAACMIANQJANQJANQJAAB1AgB1AgB1AgB1MlEAQJ0AQJ0AADCzAHUyIABAnQAguzrNdvB106q+3ug0ns5dYgkAQHMgtAgeAUA2YG7P3q14elLdjqe0tG/raNmaMKBt0AE2FFRvAQJwNrgLXF1gCywA2AILADlvgT1KO/iqtLQvBe7xrXH94gKAP3xOgIZBAIAigbciACBv4Fk5UCZQJwBQJwBQJwAAjCAAUCcAUCcAUCcAANQJANQJANQJANTJRAEAdQIAdQIAwMwC1MmAAAB1AgB1AgDACAKAM+v0Z5P1Pv/tfwEAAABAw+Dad9//+rvvvvv++5X/CwAAAAAuBnz3/w/L/g939gDAnT0A8NwJAAAjCADUCQDUCQDUCQAAdQIAdQIAdQIAdTJRAECdAECdAAAwswB1MiAAQJ0AQJ0AADCCAECdAECdAGAT6zT5Mh46k3E89SaDeHowWby4AABoAQQAKBKkOm1Xt+Lp/ep2PJ1UN+PpqLpbv7gAAGgDhCsJngDAa0Cq0/Wqil17Wd2Iv7Zf3Ykxq6pQv7gAAGgKdOdAKAgcAkACqU676SvuTb/ihz/1Ufra4/rFBQBAGyCcCw4B4IqC2XOnzvSW4NbB1uJpsHjbHACAFkAAgCKBd/YAIG/gTS6gTKBOAKBOAKBOAAAYQQCgTgCgTgCgTgAAqBMAqBMAqBMAqJOJAgDqBADqBACAmQWo0+fjeOhMTuOpO1va983ixQUAQAsgAECRwBZYALAFFgDyA7bAXhzoAkADIABAkcAWWADY5C2wAHBVwey508Fg4dRJS/tmp9ltcwAAWgABAIoE3tkDgLyBN7mAMoE6AYA6AYA6AQBgBAGAOgGAOgGAOgEAoE4AoE4AoE4AoE4mCgCoEwCoEwAAZhagTi+mq/o66dR9MUinxYsLAIAWQACAIsGSLbD35pb2TRdPnLvEEgCA5kAAgCLBaltgbe4EAFtgASDDLbBH6y6xBADgYkAAgCLBkudOW+nmYCfdHOz84pzb5kDJoAs0DAIAFAm8swcAeQNvcgFlAnUCAHUCAHUCAMAIAgB1AgB1AgB1AgBAnQBAnQBAnQBAnUwUAFAnAFAnAADMLECdPlz3XyYEAKAFEACgSLDiJqP9dRexFAns6AG2bDICgAveZGQRJwDYArsAjgDgkoC/QQMA/A0aAJDx36DhL4ADAH/7IADk97cPrvrxnhUAtAq8yQWUCdQJANQJANQJAAAjCADUCQDUCQDUCQAAdQIAdQIAdQIAdTJRAECdAECdAAAwswB1MiAAQJ0AQJ0AADCCAODMOn3r4+Pj4+OT2+fazYP1Pv/l7wAAaBH8MwAUCdzZAwB39gDAcycAAIwgAFAnAFAnAFAnAADUCQDUCQDUCQDUyUQBAHUCAHUCAMDMAtTJgAAAdQIAdQIAwAgCgNfXqZN+7WDJabB4cQEA0AIIAFAkSHXarW7E073qTjy9rD6Kp/3quH5xAQDQBgjngkMAuKIg1el6VQ2mX3EjfUX8U52qCvWLCwCApkB3DoSCwCEAJJDqtF3diqf3q9vxdFLdjKej6m794gKATQRPNg4EACgSzJ47Tb6c3v6bjOOpN5neHXwwWbxtDgBACyAAmw06wJsB7+wBQN7Am1xAmUCdAECdAECdAAAwggBAnQBAnQBAnQAAUCcAUCcAUCcAUCcTBQDUCQDUCQAAMwtQJwMCANQJALKr025aN7FdPYynZ2ndxEk1rl9cwALYv+rgA+ASQACAIkGq0866Syw3EBwCwOaBkC+4DgDNgSVbYOeX9u3FL1t5iSXwlmAHAP4YhHzBNgA0B1KdOl8/iqfuaPpDV290Gk/3PxvULy6gEbAFAH8MQr6gA1wA2AKWA29FAEDewLNyoEygTgCgTgCgTgAAGEEAoE4AoE4AoE4AAKgTAKgTAKgTAKiTiQIA6gQA6gQAgJkFqJMBAQDqBADZ1al39HE8LdsN+vjWuH5xAQDQBggAUCRYeQuszZ1AY+A6cA6wGxQofAvssgWQ+9OlfVtLR9A5oHN0BUAFABmAAABFgtkW2NGn8bR0ad9oUL+4zgfPAQC4EBAAoARgCywAbBjwrBwoE6gTAKgTAKgTAABGEACoEwCoEwCoEwAA6gQA6gQA6gQA6mSiAIA6AYA6AQBgZgHqZEAAgDoBQHZ16g3TDr5hWto3TEv7huP6xQUAQBsgAECRwBZYAMgbBAAoEiyp05O5L9tb5eICAKA5EACgSLBkC2xvdBxPu2l937lLLAEAaA4EACgSeCsCAPIGnpUDZQJ1AgB1AgB1AgDACAIAdQIAdQIAdQIAQJ0AQJ0AQJ0AQJ1MFABQJwBQJwAAzCxAnQwIAFAnAFAnAACMIAA4s06/+T/rfX73SwAAAAC4EPB/z/xc+/vhep8//2sAAAAAaBi4swcA7uwBgOdOAAAYQQCgTgCgTgCgTgAAqBMAqBMAqBMAqJOJAgDqBADqBACAmQWokwEBAOoEAOoEAIARBADqBADqBAAbWKdu/yfxtNt/J54+6B/H0xf90/rFBQBAGyAAQJEg1WmnqgavTi+rG/HX9qs7rw6dqjqsX1xAi2APKBcEACgSLKnTk3UvLgAAmgMBAIoEr7mzN173xgQAAI8uFAQAKBJ4KwIA8gaelQNlAnUCAHUCAHUCAMAIAgB1AgB1AgB1AgBAnQBAnQBAnQBAnUwUAFAnAFAnAADMLECdDAgAUCcAyK5OFnECgC2wAJDzFlirzgDAnj0AyGXPnu3bAGBHOQDkt6PczRUAcGcPAPK7s7fyQ6wfAQDQIvCsHCgTqBMAqBMAqBMAAEYQAKgTAKgTAKgTAADqBADqBADqBADqZKIAgDoBgDoBAGBmAepkQACAOgFAdnXq9t+Lp17/UTzd74/j6em7S/5VdwC4KmCQMQgAUCSwBRYAbIEFAFtgAQBYDwQAKBLM7uz9+OfxtDuc/oT1dHgcT1/9bPFeyRx4pxHQAwAgXb4AUBbwVgQA5A08KwfKBOoEAOoEAOoEAIARBADqBADqBADqBACAOgGAOgGAOgGAOpkoAKBOAKBOAACYWYA6GRAAoE4AkF2dOqNP46k3Oo6n3dE4np6PBvWLC4in+wDQJAgAUCSwBRYAbIEFAFtgAQBYD9gNChS+BbY3/DietocP4+nZcPq7j4fj+sUFAEAbIABAkcBbEQCQN/CsHCgTqBMAqBMAqBMAAEYQAKgTAKgTAKgTAADqBADqBADqBADqZKIAgDoBgDoBAGBmAepkQACAOgGAOgEAYAQBwJl1+pfRep+/+BsAAAAAuAjwD2f/3rXvfr3e53sAAAAAaBq4swcA7uwBgOdOAAAYQQCgTgCgTgCgTgAAqBMAqBMAqBMAqJOJAgDqBADqBACAmQWokwEBAOoEAOoEAIARBADqBADqBAAbWKfO14/iqTsax1NvdBpP9z8b1C8uAADaAAEAigSpTtvVrXh6Ut2Op5NqL8Kj6m794gIAoA0QAODqg51FkOp0vapizV5WN+Kv7Vd34pdV1WH94gIAoA0QAKBIkOrUS4Hbrh7G07MUuJNqXL+4gIbBB0DBYH8GAnD1wFfA64G3IgAgb+BZOVAmUCcAUCcAUCcAAIwgAFAnAFAnAFAnAADUCQDUCQDUCQDUyUQBAHUCAHUCAMDMAtTJgAAAdQKA/Oo0+TIeupNxPPUm06V9DyaLFxcwBQMAaA4EACgSLNkC+/7c0r6b8XTuEsu1wRMAAFYFAQCKBCtvgQ31iwsAgDbASns1u1mCQwB4c5DqtJu+Ymf6FT/8qcP0tcf1i+stwD0AAFYFAQCKBLPnTp30LOpgyWmweNscAIAWQACAIoF39gAgb+BNLqBMoE4AoE4AoE4AABhBAKBOAKBOAKBOAACoEwCoEwCoEwCok4kCAOoEAOoEAICZBahT2sHXSWtQu6stsQQAoDkQAKBIcClbYAEAWBkEACgS2AK7SaALFAgCAFw58IZbYOeX9n2Uvva4fnEBANAGCABQJJg9dzoYpNPWwqlzsHjbHACAFkAAgCKBd/YAIG/gTS6gTKBOAKBOAKBOAAAYQQCgTgCgTgCgTgAAqBMAqBMAqBMAqJOJAgDqBADqBACAmQWo04vpqr5OOnVfDNJp8eICAKAFEACgSLBkC+y9uaV908UT5y6xBACgORAAoEiw2hZYmzsBwBZYAGgT2AILALbAAkDOW2A/PE33/wbp/t/0l7q/WLxtDgBACyAAQJHAO3sAkDfwJhdQJlAnAFAnAFAnAACMIABQJwBQJwBQJwAA1AkA1AkA1AkA1MlEAQB1AgB1AgDAzALUyYAAAHUCAHUCAMAIAoAz6/Stj4+Pj49Pbp9rh2um7k//CQAAAAAaBu7sAYA7ewCQ4Z09dQIAdQIAdQIAwAgCAHUCAHUCAHUCAECdAECdAECdAECdTBQAUCcAUCcAAMwsQJ0MCABQJwDIrk4Hg4VT52Br4TS7uAAAaAEEACgSpDrtVjfi6V51J55eVh/F0351XL+4AABoAwQAKBKkOl2vqsH0K26kr4h/qlNVoX5xXTLoAkAZIABAkSDVabu6FU/vV7fj6aS6GU9H1d36xQUAQBsgAECRYPbc6fPx9Jbg5DSeupPpncDeN4u3zQEAaAEEACgSeGcPAPIG3uQCygTqBADqBADqBACAEQQA6gQA6gQA6gQAgDoBgDoBgDoBgDqZKACgTgCgTgAAmFmAOnUG01Na0Dc7zX5zdnEBANACCABQJLAFFgBsgQXyB4fFgY3dAgsAZwBbYIHLBIfABQFbYAHAFljgh88TIC8we+40+XJ6+2/J0r4Hk8Xb5sAbgl5DoAtcSRCAdkAHyAt4Zw8A8gbe5ALKBOoEAOoEAOoEAIARBADqBADqBADqBACAOgGAOgGAOgGAOpkoAKBOAKBOAACYWYA6GRAAoE4AkF2dZjv4tquH8fQsrZs4d4llm+ArACgMBAAoEqQ67ay7iBNoBFz+ytVDIC8QAKBNkPMW2PmlfXvxdO4Sy80AHQDYSBAAoE2wlQtIdep8nZYnjsbx1BtN1/c9+GzhtjkAAG2AAABFAm9FAEDewLNyoEygTgCgTgCgTgAAGEEAoE4AoE4AoE4AAKgTAKgTAKgTAKiTiQIA6gQA6gQAgJkFqJMBAQDqBADZ1al3NF03sWxH68mtcf3iAgCgDRAAoEiw8hbYhSWWwCrAflNgyxZYAHgDMFenxaV9+3N7BJcMauD1YBsAltdpZRDyBTuvAXcB4M3BbAvs6FE8LVva93w0qF9cANAOuF84CABQJPBWBADkDTwrB8oE6gQA6gQA6gQAgBEEAOoEAOoEAOoEAIA6AYA6AYA6AYA6mSgAoE4AoE4AAJhZgDoZEACgTgCgTgAAGEEAcGadfvP7/73W//zulwAAAABwIeA3vz/rf679tr/e56e/AgAAAICGgTt7AODOHgB47gQAgBEEAOoEAOoEAOoEAIA6AYA6AYA6AYA6mSgAoE4AoE4AAJhZgDoZEACgTgCgTgAAGEEAoE4AoE4AsIF16g0/jqfd4Xvx9HR4HE+Ph+P6xQUAQBsgAEDL4DQLkOq0U1WDV6eX1Y34a/vVnVeHTlUd1i8uAADaAAEAigRL6vRk7sv2Vrm4AABoDgQAKBKkOnU+mf741es/iqf7/elPhE/fHdQvLgAA2gAB2HTwKfAmwFsRAJA38KwcKBOoEwCoEwCoEwAARhAAqBMAqBMAqBMAAOoEAOoEAOoEAOpkogCAOgGAOgEAYGYB6mRAAIA6AUB2der2fxJPu/134umD/nE8fdE/rV9cAAC0AQIAFAlsgQWA5sDeBYAAAEUCW2ABwBZYAMh4C+zs56plS/vOvTEBAEBzIADABoPdNwbeigCAvIFn5UCZQJ0AQJ0AQJ0AADCCAECdAECdAECdAABQJwBQJwBQJwBQJxMFANQJANQJAAAzC1AnAwIA1AkAsquTRZwAYAssAOS8BdaqMwCwZ688YEdrZuA1O8ovYsUyAAB2lOcPNDwz4M4eALizBwAZ39lb+SHWjwAAaBF4Vg6UCdQJANQJANQJAAAjCADUCQDUCQDUCQAAdQIAdQIAdQIAdTJRAECdAECdAAAwswB1MiAAQJ0AILs6dfvvxVOv/yie7vfH8fR02b/qDgBA8yAAQN7gi2aALbAAYAssAGS8Z2/58sQ7q1xcAAA0BwIAFAlmd/Z+/PN42h2mpX3D43j66meLNyYAoEHwFKjf+gCAooC3IgAgb+BZOVAmUCcAUCcAUCcAAIwgAFAnAFAnAFAnAADUCQDUCQDUCQDUyUQBAHUCAHUCAMDMAtTJgAAAdQIAdQIAwAgCgDPr9Nv+ep+f/goAAAAAGgbXfvP79T6/+yUAAAAANAyu3d3qbA1W/88fbkwAANAeCABwlcHWD//1g6r/l+dOAOC5EwB4KwIAACMIANQJANQJANQJAAB1AgB1AgB1AgB1MlEAQJ0AQJ0AADCzAHUyIABAnQBAnQAAMIIAYIU6dUafxlN3dBxPu6PTeHo+GtQvLgAA2gABAIoEqU47VRX//JPqRvy1/Wovwqo6rF9cQDZg643BbSB/EACgSLCkTi/nhtydVcYoAADNgQAAlw2uXwZIdeoNP46n7eHDeHo2nP7u4+G4fnEBANAGCABQJPBWBADkDTwrB8oE6gQA6gQA6gQAgBEEAOoEAOoEAOoEAIA6AYA6AYA6AYA6mSgAoE4AoE4AAJhZgDoZEACgTgCQXZ06o0fx1B2N46mXlvbdX7bEEgCA5kEAgCJBqtN2dSueZkv7TqZL+7aOqrv1iwsALg3slAQCAFwxUK0EUp2ur7vEEgAuDdgCCwCbttT1LbbApsBtV2lpXwrcSTWuX1wAALQBAgDMgf1FsLsEfHUe6G0E8FYEAOQNPCsHygTqBADqBADqBACAEQQA6gQA6gQA6gQAgDoBgDoBgDoBgDqZKACgTgCgTgAAmFmAOhkQAKBOAJBfnSZfxkN3Mo6n3mS6tO/BZPHiAgCgBRAAoEhgCyzw/8FNIFcQAKBIsPIW2FC/uAAAaGP1bQDOAF3gSoNUp930FTvTr/jhTx2mrz2uX1wAALQBAtAOuDcH7gJngr22gLciACBv4Fk5UCZQJwBQJwBQJwAAjCAAUCcAUCcAUCcAANQJANQJANQJANTJRAEAdQIAdQIAwMwC1MmAAAB1AoD86pR28HXSqr7uZBBP5y6xBACgORAAoEiwZAvs++susQQAoDkQAKBIYAvsJoEuUCAIAHDlwBtugZ1fC/hR+trj+sUFAEAbIABAkWD23OlgkE5bC6fOweJtcwAAWgABAIoE3tkDgLyBN7mAMoE6AYA6AYA6AQBgBAGAOgGAOgGAOgEAoE4AoE4AoE4AoE4mCgCoEwCoEwAAZhagTgYEAKgTAGRTp8PBep//+k8AAADrgc56nz8BigFn/6/NtW99fHx8fHxy+7izBwDu7AGA504AABhBAKBOAKBOAKBOAACoEwCoEwCoEwCok4kCAOoEAOoEAICZBaiTAQEA6gQA6gQAgBEEAOoEAOoEAJtYpxen6TSIh86L6S91XyxeXAAAtAACABQJUp22q1vxdK+6E08vq4/i6ai6W7+4ACArcHJVQSgIHANAAqlO16tqMB0LN+Kv7U//VLeqQv3iuqrgCNhMcGX/tzUAQJEg1Wl33X/0272i//ha/A8qxxsKTq4q8E/UQOE/O7n1DwCeOwFAfs+dVv14zwoAWgXe5ALKBOoEAOoEAOoEAIARBADqBADqBADqBACAOgGAOgGAOgGAOpkoAKBOAKBOAACYWYA6fThYOHV+sbVwml1cQMPgBQDMX74AUBSY22Q0XYa0bJnM/uIiFgAA2gABAIoEq22B7ay7xLJT+uZOALAFFgAuZAvsbAff+9XteDqpbsbTuctEMwcfAcAmgwAA1qdsmAAADVxJREFURYLZc6fPpzv4OunU/WaQTou3zQEAaAEEACgSeGcPAPIG3uQCygTqBADqBADqBACAEQQA6gQA6gQA6gQAgDoBgDoBgDoBgDqZKACgTgCgTgAAmFmAOh0M0mlr4dQ5WLy4AABoAQQAKBLYAgsAtsACgC2wwBUDlro2DuwGBd4SHG4mKGALLABsNAgAUCSYPXeafDm9JThJS/sm0zuBDyaLt80BAGgBBAAoEnhnDwDyBt7kAsoE6gQA6gQA6gQAgBEEAOoEAOoEAOoEAIA6AYA6AYA6AYA6mSgAoE4AoE4AAJhZgDoZEACgTgCQXZ1mO/g+mFvaN/3dc5dYFgl2gE0Fe42DhxcKAgAUCWyBBYC5nZQZggBcGugClwiWbIF9Mre0L/5TY+fcJZYAADQHAvDW4OYbgi3gEkGqUyft4OtOxvHUS+v7liyxBACgDRAAoEjgrQgAyBt4Vg6UCdQJANQJANQJAAAjCADUCQDUCQDUCQAAdQIAdQIAdQIAdTJRAECdAECdAAAwswB1MiAAQJ0AQJ0AADCCAODMOn336/U+3wMAAABA0+Dav4zW+/zlPwAAADQK/gIARu7sAYA7ewDguRMAAEYQAKgTAKgTAKgTAADqBADqBADqBADqZKIAgDoBgDoBAGBmAepkQACAOgGAOgEAYAQBgDoBgDoBwAbWqTf8OJ62hw/j6dlw+ruPh+P6xQUAQBsgAECRINVpp6oGr04vqxvx1/arO68Onao6rF9cAAC0AQJQGLgOnFWnJ3NftrfKxQUAGwC2NhWEJeA2AFx5kOrUGX0aT93RcTztjk7j6floUL+4AABoAwSgHdAD8gLeigCAvIFn5UCZQJ0AQJ0AQJ0AADCCAECdAECdAECdAABQJwBQJwBQJwBQJxMFANQJANQJAAAzC1AnAwIA1AkAsqvTbAff7vC9eHo6PI6nc5dYAgDQHAgAkA/Ybg/YAgsAtsACQH7AFlgAyBsEYOPBFvAGYLYF9pO0g++TR9Mf+t6d/vj1/N1B/eK6EHAfAIDzQQCAIoG3IgAgb+BZOVAmUCcAUCcAUCcAAIwgAFAnAFAnAFAnAADUCQDUCQDUCQDUyUQBAHUCAHUCAMDMAtTJgAAAdQKA7OrU/fFP4ml3+E48fZCW9n3xs9P6xQUAQBsgAECO4GnTwBZYALAFFsgf7BUHbIEFAFtgASA/MLuz15/+JRy9flra1x9PfyTrL96YAACgBRAKAgNgE8EXzQBvRQBA3sCzcqBMoE4AoE4AoE4AABhBAKBOAKBOAKBOAACoEwCoEwCoEwCok4kCAOoEAOoEAICZBaiTAQEA6gQA2dWp2087+PppLWD/OJ6+WPavugMA0DwIAFAksGcPaBC8BN4e2A0K2AJrQAAXDDT8AoDdoEDxW2DdXAEAd/YAILc7eys/xPoRAAAtAs/KgTKBOgGAOgGAOgEAYAQBgDoBgDoBgDoBAKBOAKBOAKBOAKBOJgoAqBMAqBMAAGYWoE4GBACoEwCoEwAARhAAnFmnvz8a3lrnP//hrwEAAACgYXDtb/9tvc+//ncAAAAAaBi4swcA7uwBgOdOAAAYQQCgTgCgTgCgTgAAqBMAqBMAqBMAqJOJAgDqBADqBACAmQWokwEBAOoEAOoEAIARBADqBADqBAAbWKfOJ5/GU6//KJ7u98fx9PzdQf3iAgCgDRAAoEiQ6rRTVfHPP6luxF/br/YirKrD+sUFAEAbIABAkWBJnV7OfdmdVS4uAACaAwEAigSpTr3hx/G0O3wvnp4Oj+Pp8XBcv7gAAGgDBAAoEngrAgDyBp6VA2UCdQIAdQIAdQIAwAgCAHUCAHUCAHUCAECdAECdAECdAECdTBQAUCcAUCcAAMwsQJ0MCABQJwDIrk6dUdrBNzqOp93ROJ6ejwb1iwsAigOnlwECABQJbIEFAFtgWwRbwDrgdsHAFlgAsAUWADZiC+z28GE8PRtOf/fcJZYAADQHAgAUCbwVAQB5A8/KgTKBOgGAOgGAOgEAYAQBgDoBgDoBgDoBAKBOAKBOAKBOAKBOJgoAqBMAqBMAAGYWoE4GBACoEwBkV6fO6FE8ddNyzF5a2nd/2RJLAACaBwEAigRze/ZuxdNsad9JWtp3tGxN2MaBu8DmgH2gdvkCQFnAFlgAsAUWAC4ZXD9vC+zRNHDbVVralwJ3cmtcv7gAAGgDBAAoEngrAgDyBp6VA2UCdQIAdQIAdQIAwAgCAHUCAHUCAHUCAECdAECdAECdAECdTBQAUCcAUCcAAMwsQJ0MCABQJwDIrk6dr7+Mp2VL+x58tnBxARmDz4CrAwIAFAlSnbbP29y5tWSJJQAAbYAAbAC4CVw4SHW6/pqlfaF+cQFAW+CwaBCAKwy6wJkg1Wk3fcVOWtr3VQrcfjWuX1xAvuDlFQPHRYMAAEUCb0UAQN7As3KgTKBOAKBOAKBOAAAYQQCgTgCgTgCgTgAAqBMAqBMAqBMAqJOJAgDqBADqBACAmQWokwEBAOoEAOoEAIARBABn1mnvxXqfv/pHAAAAAGgYXPvWx8fHx8cnt487ewDgzh4AeO4EAIARBADqBADqBADqBACAOgGAOgGAOgGAOpkoAKBOAKBOAACYWYA6GRAAoE4AoE4AABhBAKBOAKBOALCJdfp8HA+dyWk8dSeDeOp9s3hxAQDQAggAUCRIddqubsXT+9XteDqpbsbTUXW3fnEBANAGCABQJEh1ul5VsWsvqxvx1/arOzFmVRXqF9clgy4AlAECABQJUp1201fcm37FD3/qo/S1x/WLCwCANkAAgCLB7LnTh9NbglsH01PnYGvhNLttDgBACyAAQJHAO3sAkDfwJhdQJlAnAFAnAFAnAACMIABQJwBQJwBQJwAA1AkA1AkA1AkA1MlEAQB1AgB1AgDAzALU6cV0VV/nxWDh1H2xeHEBANACCABQJFiyBfbe3NK+6eKJc5dYArmAO8AVBAEAigSrbYG1uRMAbIEFgEvaAruYupdzqTuuX1xAI2AbaAucbAgIAFAkWPLcaWvuNuHWKrfNgYsEHwLA8hvzAFAU8M4eAOQNvMkFlAnUCQDUCQDUCQAAIwgA1AkA1AkA1AkAAHUCAHUCAHUCAHUyUQBAnQBAnQAAMLMAdTr/X576xeLFBQBACyAAQJFgbpPRdBnSst0w+8t29AAA0DwIAFAksAUWAGyBBYCMt8D66yoAIEsQAKBIsPRvH5yeuqv+5WkAADQFAgAUCbyzBwB5A29yAWUCdQIAdQIAdQIAwAgCAHUCAHUCAHUCAECdAECdAECdAECdTBQAUCcAUCcAAMwsQJ0OBum0tXDqHCxeXAAAtAACABQJbIEFAFtgAWBTt8B21l1iCTQCbFAtEdgNClw9cLgCWLIF9v25pX034+ncJZYAADQHAgAUCWbPnSZfTm8JTtLSvsn0TuCDyeJtcwAAWgABAIoE3tkDgLyBN7mAMoE6AYA6AYA6AQBgBAGAOgGAOgGAOgEAoE4AoE4AoE4AoE4mCgCoEwCoEwAAZhagTgYEAKgTAKgTAABGEACcWadvv/3+u3X+8y0AAAAANA2u/acX33y+zn/+6h8BAAAAoGHgzh4AuLMHAJ47AQBgBAGAOgGAOgGAOgEAoE4AoE4AoE4AoE4mCgCoEwCoEwAAZhagTgYEAKgTAKgTAABGEACoEwCoEwBsYJ161e142q4extOzavq7J9W4fnEBAHAh4IPzQQCAtwH7mwpSna5X1eDV6WV1I33FnVeHTlUd1i8uAADaAAEAigSpTtvVrXh6khp2Uu3FLztK0UsXFwAAbYAAAEWCVKfO14/iqTua/tDVG53G0/3PBvWLCwCANkAAGgUjIFPgrQgAyBt4Vg6UCdQJANQJANQJAAAjCADUCQDUCQDUCQAAdQIAdQIAdQIAdTJRAECdAECdAAAwswB1MiAAQJ0AILs69YYfx9P2MC3tG05/9/FwXL+4AABoAwQAKBKkOu2su8QSAIA2QCgZWIhaMJivUzzNlvbtp6V9yy8uAAAaB6FFcAsAsgGzLbCjT+OpOzqOp920tO/5aFC/uAAAaAMEACgSeCsCAPIGnpUDZQJ1AgB1AgB1AgDACAIAdQIAdQIAdQIAQJ0AQJ0AQJ0AQJ1MFABQJwBQJwAAzCxAnQwIAFAnAMiuThZxAoAtsEBb4Bh4HbAFFgBsgQWA/MCSOj2Z+7K9VS4uAACaAwEAigRLtsD2Ro/iaXc0/fHr3CWWAHAmOAbeFgQAKBJ4KwIA8gaelQNlAnUCAHUCAHUCAMAIAgB1AgB1AgB1AgBAnQBAnQBAnQBAnUwUAFAnAFAnAADMLECdDAgAUCcAyK5O3R//PJ52h+/E0wdpad9XPzutX1yXA54CQGEgAECRwBZYALAFFgBsgQUAYD1gNyhQ+BbYbv+9eOr1p6s+7/fH0x/J+os3JgAAaAEEACgSeCsCAPIGnpUDZQJ1AgB1AgB1AgDACAIAdQIAdQIAdQIAQJ0AQJ0AQJ0AQJ1MFABQJwBQJwAAzCxAnQwIAFAnAFAnAACMIAA4s06/7a/3+emvAAAAAOAiwDkF+n+Lp2llrSnPQAAAAABJRU5ErkJggg==';
            img.onload = function () {
				ctximg.drawImage(img, 0, 0, canvasforimg.width, canvasforimg.height);

					ctximg.font = "35px Verdana";
					ctximg.fillStyle = '#000';
					ctximg.fillText("Setting : 25mm/Sec  10mm/mv", 20 , 1680);
					ctximg.fillText("Device : Medicodb EDS V2.0.5 (M)", 2600 , 1680);
					callback(canvasforimg.toDataURL())
			 };
}
	function  _initImage() {
        var leadName = ["I","II", "III","aVR", "aVL","aVF","V1","V2","V3", "V4","V5" ,"V6" , "II"];
        var contextObjectImgListLc = []
        var horizontal = 3
        var widthCan = canvas.width / horizontal;

        var fromtop = 10;
        var margin = (1*printscal);
        ctx.clearRect(0, 0, canvas.width, canvas.height);
       ctximg.clearRect(0, 0, canvas.width, canvas.height);
	     // debugger;
        var map = [
            {key: 1, opx: 2, fromtop: fromtop, end: (1 * widthCan)},
            {key: 2, opx: (1 * widthCan + margin), fromtop: fromtop, end: (2 * widthCan)},
            {key: 3, opx: (2 * widthCan + margin), fromtop: fromtop, end: (3 * widthCan)},

            {key: 1, opx: 2, fromtop: (fromtop + 1 * height), end: (1 * widthCan)},
            {key: 2, opx: (1 * widthCan + margin), fromtop: (fromtop + 1 * height), end: (2 * widthCan)},
            {key: 3, opx: (2 * widthCan + margin), fromtop: (fromtop + 1 * height), end: (3 * widthCan)},

            {key: 1, opx: 2, fromtop: (fromtop + 2 * height), end: (1 * widthCan)},
            {key: 2, opx: (1 * widthCan + margin), fromtop: (fromtop + 2 * height), end: (2 * widthCan)},
            {key: 3, opx: (2 * widthCan + margin), fromtop: (fromtop + 2 * height), end: (3 * widthCan)},

            {key: 1, opx: 2, fromtop: (fromtop + 3 * height)+20, end: (1 * widthCan)},
            {key: 2, opx: (1 * widthCan + margin), fromtop: (fromtop + 3 * height)+20, end: (2 * widthCan)},
            {key: 3, opx: (2 * widthCan + margin), fromtop: (fromtop + 3 * height)+20, end: (3 * widthCan)},

            {key: 4, opx: 36*printscal, fromtop: (fromtop + 4 * height), end: (canvas.width)},

        ];
        py = (4 * height + (55*printscal))
        ctx.beginPath();
		//draw STD
        ctx.lineJoin = "round";
        ctx.strokeStyle = '#ff000';
        ctx.lineWidth = 3;
        /*ctx.moveTo(0*printscal, py);
        ctx.lineTo(5*printscal, py);*/
        ctx.moveTo(5*printscal, py);
        ctx.lineTo(5*printscal, py-(39*printscal));
        ctx.lineTo(35*printscal, py-(39*printscal));
        ctx.lineTo(35*printscal, py);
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
    function writebase64incanvas (callback, base64) {

		img = new Image;
        img.src = base64;

		img.onload = function () {
				ctximg.drawImage(img, 0, 0, canvas.width, canvas.height);
				//callback(canvasforimg.toDataURL('image/jpeg',1.0));
				callback(canvasforimg.toDataURL('image/jpeg',0.5));
			 };


    }
    function getContextObject (start, end, width, height, px, py, opx, opy, speed, scanBarWidth, counter, currentsample, name, fromTop, newCon, isstart) {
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
    function savecanvas (callback, _5000data) {
			//debugger;
			var horizontal = 3
			var widthCan = canvas.width / horizontal;
			var margin = (15*printscal);


				var contextObjectlistIm = _initImage();
			   var data =JSON.parse(_5000data);

			//	var data =_5000data;
               // console.log("data.lenght :: "+data.length)
				for (var i = 500; i < data.length; i++) {
					var _12LeadObjectIm = JSON.stringify(data[i]).replace("]","").replace("[","").replace("\"","").split(",");
					//var _12LeadObjectIm = data[i].split(",");
					//console.log("_12LeadObjectIm:::"+_12LeadObjectIm+"  _12LeadObjectIm.length::"+_12LeadObjectIm.length);

					drowCanvasIm(_12LeadObjectIm, contextObjectlistIm, i);
				}

				ctx.clearRect(0, 0, 3, 400* printscal);

				ctx.clearRect((widthCan ) , 0, 5, 400*printscal);
				ctx.clearRect((2*widthCan ) , 0, 5, 400*printscal);

				ctx.strokeStyle = '#000';
				ctx.lineWidth = 2;

				ctx.moveTo(0, 0);
				ctx.lineTo(0, height* 5.3);

				ctx.moveTo(0, 0);
				ctx.lineTo(3* widthCan, 0);

				ctx.moveTo(3* widthCan,height* 5.3);
				ctx.lineTo(3* widthCan, 0);

				ctx.moveTo(0,1700);
				ctx.lineTo(3* widthCan, 1700);

				/*ctx.moveTo(0,height);
				ctx.lineTo(3* widthCan, height);
				ctx.moveTo(0,height*2);
				ctx.lineTo(3* widthCan, height*2);
				ctx.moveTo(0,height*3);
				ctx.lineTo(3* widthCan, height*3);
				ctx.moveTo(0,height*4);
				ctx.lineTo(3* widthCan, height*4);
				ctx.moveTo(widthCan,0);
				ctx.lineTo(widthCan, height*4);
				ctx.moveTo(widthCan*2,0);
				ctx.lineTo(widthCan*2, height*4);
				ctx.moveTo(widthCan*3,0);
				ctx.lineTo(widthCan*3, height*4);*/
				ctx.stroke();
				ctx.font = "35px Verdana";
				ctx.fillStyle = '#000';
				ctx.fillText("STD", 10*printscal, py+40);
				setbackGround(function (data) {
					writebase64incanvas(function (dataofmarge) {
						callback(dataofmarge);
					}, canvas.toDataURL());
				});





    }
     function drowCanvasIm(_12LeadObject, contextObjectlistIm, i) {
        if (_12LeadObject != null) {

                for (var i = 0; i < _12LeadObject.length; i++) {
                    if (contextObjectlistIm[i].opx < contextObjectlistIm[i].end) {
                    //change
                        loopImage(contextObjectlistIm[i], ((minusparam-parseFloat(_12LeadObject[i]))/divideparam)+addparam, true);
                         // loopImage(contextObjectlistIm[i], parseFloat(_12LeadObject[i]), true);
                    }
                }

           // contextObjectlistIm[12].w = contextObjectlistIm[12].w * 3;
            if (contextObjectlistIm[12].opx < contextObjectlistIm[12].end) {
				//debugger;
				//change
                loopImagelastlead(contextObjectlistIm[12],((minusparam-parseFloat(_12LeadObject[1]))/divideparam)+addparam, true);
               // loopImagelastlead(contextObjectlistIm[12], parseFloat(_12LeadObject[1]), true);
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
				ctx.lineCap="round";
                ctx.lineJoin = "round";
                ctx.font = "40px Verdana";
                ctx.fillStyle = '#000000';
                ctx.fillText(drow.name, 23 , drow.fromTop + 30);
            } else {

                drow.px = drow.counter;
                drow.py = (pyObject*printscal) + drow.fromTop;//add data to float graph vertical
				ctx.beginPath();
				ctx.lineCap="round";
                ctx.lineJoin = "round";
				ctx.lineWidth = 2.5;
                ctx.moveTo(drow.opx, drow.opy);
                ctx.lineTo(drow.px, drow.py);
                ctx.strokeStyle = '#000000';
				ctx.stroke();
                drow.opx = drow.px;
                drow.opy = drow.py;
             //   drow.counter = drow.counter + (0.25 *printscal);
                drow.counter = drow.counter + 0.99;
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
                ctx.fillText(drow.name, drow.start+5, drow.fromTop + 30);

            } else {

                drow.px = drow.counter;
                drow.py = (pyObject*printscal) + drow.fromTop;//add data to float graph vertical
				ctx.beginPath();
				ctx.lineCap="round";
                ctx.lineJoin = "round";
				ctx.lineWidth = 2.5;
                ctx.moveTo(drow.opx, drow.opy);
                ctx.lineTo(drow.px, drow.py);
                ctx.strokeStyle = '#000000';
				ctx.stroke();
                drow.opx = drow.px;
                drow.opy = drow.py;
               // drow.counter = drow.counter + (0.25 *printscal);
                 drow.counter = drow.counter + 0.99;
                drow.currentsample++;
            }
        }

        return drow;
    }
