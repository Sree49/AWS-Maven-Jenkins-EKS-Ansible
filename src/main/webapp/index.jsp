<%@ page language="java" contentType="text/html;charset=UTF-8" %>

<html>
<head>
<title>Calculator Application</title>

<style>
body{
    font-family: Arial;
    text-align:center;
    margin-top:50px;
}

input{
    padding:10px;
    margin:5px;
}

button{
    padding:10px 20px;
    background:green;
    color:white;
    border:none;
}

.result{
    margin-top:20px;
    font-size:24px;
    color:blue;
}
</style>

<script>

function calculate(){

    let num1=parseFloat(document.getElementById("num1").value);
    let num2=parseFloat(document.getElementById("num2").value);

    let result=num1+num2;

    document.getElementById("result").innerHTML=
        "Result = " + result;
}

</script>

</head>

<body>

<h1>Calculator Web Application</h1>

<input type="number" id="num1" placeholder="First Number">

<br>

<input type="number" id="num2" placeholder="Second Number">

<br><br>

<button onclick="calculate()">Add Numbers</button>

<div id="result" class="result"></div>

</body>
</html>