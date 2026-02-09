CREATE PROCEDURE [Beta_USP_AutoChangeRequirementStatus]

/*
    Created By : Sandip Patel.
    Created ON : 11/18/2019
    Description :	
    
    Requirement Status Auto close, when those requirements are 4 month above. 

    Peremeters : EXEC [DBO].[Beta_USP_AutoChangeRequirementStatus]

*/

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

             DECLARE @body VARCHAR(MAX);
             DECLARE @Finalbody VARCHAR(MAX), @ViewBody VARCHAR(MAX)= '', @EmailTo VARCHAR(1000)= '', @TLEmail VARCHAR(1000)= '', @AMEmail VARCHAR(1000)= '';
             SELECT @ViewBody = ViewContent
             FROM ViewMaster
             WHERE ViewName = 'Requirement Status Update';
             IF OBJECT_ID('tempdb..#TempOpenRequirements') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempOpenRequirements;
                 END;


             SELECT  SM.StatusName,
                           CLM.ClientName,
                           RM.RequirementID,
                           ISNULL(ReOpenDate, RD.CreatedDate) CreatedDate,
                           RM.RequirementCode,
                           JTM.JobTitleText,
                           ISNULL(TLUM.DisplayUserName, ' ') TLName,
                           ISNULL(AMUM.DisplayUserName, ' ') AMName,
                           TLUM.UserEmail AS TLEmail,
                           AMUM.UserEmail AS AMEmail
             INTO #TempOpenRequirements
             FROM RequirementMaster RM WITH (NOLOCK)
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                  INNER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID
                  INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                  INNER JOIN ClientMaster CLM WITH (NOLOCK) ON RM.ClientID = CLM.ClientID
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                  INNER JOIN RequirementUserTxn RAT WITH (NOLOCK) ON RAT.RequirementID = RM.RequirementID
                  LEFT JOIN UserMaster TLUM WITH (NOLOCK) ON TLUM.UserID = RAT.TeamLead
                  LEFT JOIN UserMaster AMUM WITH (NOLOCK) ON AMUM.UserID = RAT.AccountManager
             WHERE SM.StatusID = 1
                   AND RD.ModifiedDate < DATEADD(month, -4, GETDATE());


             UPDATE RequirementStatusTxn
               SET
                   StatusID = 3
             FROM #TempOpenRequirements AS X
             WHERE X.RequirementID = RequirementStatusTxn.RequirementID;

             --Select * from #TempOpenRequirements 
             WITH SSA
                  AS (
                  SELECT DISTINCT
                         x.Data
                  FROM #TempOpenRequirements WITH (NOLOCK)
                       CROSS APPLY DBO.Split(TLEmail, ';') X
                  WHERE TLEmail IS NOT NULL
                  UNION
                  SELECT DISTINCT
                         x.Data
                  FROM #TempOpenRequirements WITH (NOLOCK)
                       CROSS APPLY DBO.Split(AMEmail, ';') X
                  WHERE AMEmail IS NOT NULL)
                  SELECT @EmailTo = STUFF(
                                         (
                                             SELECT DISTINCT
                                                    ';'+DATA
                                             FROM SSA WITH (NOLOCK)
                                             FOR XML PATH('')
                                         ), 1, 1, '');

             SET @body = CAST(
                             (
                                 SELECT td = StatusName+'</td><td>'+ClientName+'</td><td>'+CAST(RequirementID AS VARCHAR(30))+'</td><td>'+CAST(CreatedDate AS VARCHAR(30))+'</td><td>'+RequirementCode+'</td><td>'+JobTitleText
                                 FROM #TempOpenRequirements
                                 FOR xml PATH('tr'), TYPE
                             ) AS VARCHAR(MAX));
             SET @body = N'<table cellpadding="1" cellspacing="1" border="1" style="font-family: Verdana,Geneva,sans-serif; color: #002; font-size: 12px;" >'+'<tr><th>StatusName</th><th>ClientName</th><th>RequirementID</th><th>CreatedDate</th><th>RequirementCode</th><th>JobTitleText</th></tr>'+REPLACE(REPLACE(@body, '&lt;', '<'), '&gt;', '>')+'</table>';
             SELECT @Finalbody = REPLACE(@ViewBody, '#ListOfJobs#', @body); 


             --Select @Finalbody 
             --Select @Finalbody 
             --Select * from EmailNotificationToUser where SenderUserID = 55
             INSERT INTO EmailNotificationToUser
             (EmailTo,
              EmailSubject,
              EmailBody,
              SentDate,
              FromEmailID,
              SenderUserID,
              IsMailSent,
              MailAttempt,
              CompanyID
             )
                    SELECT @EmailTo,
                           'Job status from open to close',
                           @Finalbody,
                           GETDATE(),
                           1,
                           55,
                           0,
                           0,
                           1;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

