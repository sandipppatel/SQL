CREATE PROCEDURE [usp_EmailService_Notification]  
/*
Author : VShah
Created date :07/27/2018
Description :Read EmailService notification
*/    
AS  
  
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
SET NOCOUNT ON  
SET ANSI_WARNINGS OFF  
SET ARITHABORT OFF  
SET ARITHIGNORE ON  
  
  
DECLARE @vRecipients AS VARCHAR (MAX)  
DECLARE @vCopy_Recipients AS VARCHAR (MAX)  

DECLARE @sdate AS DATE 

DECLARE @PVAL AS int
--DECLARE @Tgrowth AS TINYINT

DECLARE @vSubject AS NVARCHAR (255)  

 
DECLARE @vXML_String AS NVARCHAR (MAX)  
DECLARE @vBody AS NVARCHAR (MAX)  
 
 DECLARE @DT1 DATETIME = DATEADD(hh,-1, GETDATE())
,  @DT2 DATETIME = GETDATE()
----  
  
SET @vRecipients = 'spsupport@rangam.com'  
SET @vCopy_Recipients = 'vipul@rangam.com;SystemAdmin@rangam.com;spsupport@rangam.com'   
  
  Declare @REmail table ( Sdate datetime,Edate datetime , SentEmail int,ReadEmail int )

--insert into @REmail (Sdate,Edate,SentEmail,ReadEmail)
 

  
 
 


SET @vSubject = 'Email Service Notification - Sourcepros  '  
SET @vXML_String = ''  
SET @vBody = ''  
  
------  
   


--  
SET @vXML_String =  
  
 CONVERT (NVARCHAR (MAX),  
  (  
   SELECT  
     '',X.Sdate AS 'td'  
    ,'',X.Edate AS 'td'  
    ,'',X.SentEmail AS 'td'  
    ,'',X.ReadEmail AS 'td'  
 
   FROM  
    @REmail as x
  where ReadEmail <= 10
   FOR  
    XML PATH ('tr')  
  )  
 )  
  
  select @PVAL = ReadEmail from @REmail

SET @vBody = @vBody+  
  
 '  
  <br><br>  Email Service Notification - SourcePros Server </center></h3>  
  <center>  
   <table border=1 cellpadding=2>  
    <tr>  
     <th>Start_Date</th>  
     <th>End_Date </th>  
     <th>TotalSentEmails</th>  
     <th>TotalReadEmails</th>  
      
    </tr>  
 '  
  
  
SET @vBody = @vBody+@vXML_String+  
  
 '  
   </table>  
  </center>  
 '  
  
  
SET @vBody =  
  
 '  
  <html>  
   <body>  
   <style type="text/css">  
    table {font-size:9.0pt;font-family:Arial;text-align:left;}  
    tr {text-align:left;}  
   </style>  
 '  
  
 +@vBody+  
  
 '  
   </body>  
  </html>  
 '  

SET @vBody = REPLACE (@vBody,'<td>right_align','<td align="right">')  

if @PVAL <=10 
begin
-----  
EXEC msdb.dbo.sp_send_dbmail  
  
  @recipients = @vRecipients  
 ,@copy_recipients = @vCopy_Recipients  
 ,@subject = @vSubject  
 ,@body = @vBody  
 ,@body_format = 'HTML'

 end

GO

