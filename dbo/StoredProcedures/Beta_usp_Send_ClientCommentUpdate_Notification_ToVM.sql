
CREATE PROCEDURE [dbo].[Beta_usp_Send_ClientCommentUpdate_Notification_ToVM]
-- =============================================
-- Author:	 Haresh Kyada
-- Create date: 08/09/2021
-- Description: send Client comment update email to Client contact person on requirement level
-- EXEC Beta_usp_Send_ClientCommentUpdate_Notification_ToVM 1,1081,'10949149,10862599,10878634,10808800,10765434,10947079,'
-- =============================================
@CompanyID TINYINT = 0
,@UserID INT = 0
,@SelectionIDs VARCHAR(2000)=NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

			 Declare @RoleID INT = 0
			 ,@FromEmailID INT = 1
			 ,@FromEmail VARCHAR(50) = NULL
			 ,@Subject VARCHAR(100) ='Rangam: On-boarding Status Update';
			 
			 --Email body
             DECLARE @EmailBody VARCHAR(MAX)= NULL;
             
			 SELECT @EmailBody = ViewContent
             FROM ViewMaster WITH (NOLOCK)
             WHERE ViewPath = '/Views/MailTemplate/ClientCommentUpdateNotification.cshtml'
             AND CompanyID = @CompanyID;
             

             --select the selectionID
			 DECLARE @TblSelection AS TABLE(RowNum INT,SelectionID INT)

			 INSERT INTO @TblSelection(RowNum,SelectionID)
			 SELECT ID,data from [dbo].[Split](@SelectionIDs,',')
             
			 
			 DECLARE @TblSend AS TABLE(RowNum INT
				,CandidateName VARCHAR(100)
				,RequirementCode VARCHAR(150)
				,AccountManagerID INT
				,AccountManagerEmail VARCHAR(255)
				,Comment VARCHAR(MAX)
				,ClientContactName VARCHAR(100)
				,ClientContactEmail VARCHAR(255)
				,OfferAcceptedID INT
				,ClientContactTxnID INT
				,DocumentComplete VARCHAR(30)
				,CriminalComplete VARCHAR(30)
				,DrugTestComplete VARCHAR(30)
				,EmploymentComplete VARCHAR(30)
				,EducationComplete VARCHAR(30))


			 INSERT INTO @TblSend(RowNum
				,CandidateName
				,RequirementCode
				,AccountManagerID
				,AccountManagerEmail
				,Comment
				,ClientContactName
				,ClientContactEmail
				,OfferAcceptedID
				,ClientContactTxnID
				,DocumentComplete
				,CriminalComplete
				,DrugTestComplete
				,EmploymentComplete
				,EducationComplete
				 )
             SELECT ROW_NUMBER() OVER (
					ORDER BY S.SelectionID
					) AS RecordNo
				,CM.FirstName + ' ' + ISNULL(CM.LastName, '') AS 'CandidateName'
				,RM.RequirementCode
				,isnull(AMuser.UserID, 0) AS AMuserID
				,AMEmail=CONCAT(AMuser.useremail,';',SDMUser.useremail)
				,Comment =(SELECT top 1 ClientComments
                               FROM OfferAcceptedClientCommentTxn oct WITH(NOLOCK) 
							   LEFT JOIN (
									SELECT Row_NUMBER() OVER (PARTITION BY OfferAcceptedID ORDER BY SendDate DESC)RowNum 
										,SendDate
										,OfferAcceptedID
									FROM OfferAcceptedClientCommentEmailTxn OAET WITH(NOLOCK)								
								)Sends ON Sends.OfferAcceptedID=OCT.OfferAcceptedID AND RowNum=1
								where Oct.OfferAcceptedID = Oam.OfferAcceptedID --AND oct.CreatedDate>=ISNULL(sends.SendDate,oct.CreatedDate)
								ORDER BY oct.CreatedDate DESC)
				,CCT.ClientContactName
				,CCT.Email				
				,oam.OfferAcceptedID
				,CCT.ClientContactTxnID
				,DocumentComplete=CASE WHEN IsDocumentComplete=1 THen 'Complete' 
					WHEN IsDocumentComplete=0 THEN 'In-Process'
					WHEN IsDocumentComplete=2 THEN 'Candidate Unresponsive'
					WHEN IsDocumentComplete=3 THEN 'Fail'
					 END
				,CriminalComplete=CASE WHEN IsCriminalComplete=1 THen 'Complete' 
					WHEN IsCriminalComplete=0 THEN 'In-Process'
					WHEN IsCriminalComplete=2 THEN 'Candidate Unresponsive'
					WHEN IsCriminalComplete=3 THEN 'Fail'
					END
				,DrugTestComplete=CASE WHEN IsDrugTestComplete=1 THen 'Complete'
					WHEN IsDrugTestComplete=0 THEN 'In-Process'
					WHEN IsDrugTestComplete=2 THEN 'Candidate Unresponsive'
					WHEN IsDrugTestComplete=3 THEN 'Fail'
					END
				,EmploymentComplete=CASE WHEN IsEmploymentComplete=1 THen 'Complete'
					WHEN IsEmploymentComplete=0 THEN 'In-Process'
					WHEN IsEmploymentComplete=2 THEN 'Candidate Unresponsive'
					WHEN IsEmploymentComplete=3 THEN 'Fail'
					END
				,EducationComplete=CASE WHEN IsEducationComplete=1 THen 'Complete'
					WHEN IsEducationComplete=0 THEN 'In-Process'
					WHEN IsEducationComplete=2 THEN 'Candidate Unresponsive'
					WHEN IsEducationComplete=3 THEN 'Fail'
					END
			FROM Selection S WITH(NOLOCK)
			INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
			INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID
			
			INNER JOIN ClientMaster CL WITH(NOLOCK) ON RM.ClientID = CL.ClientID
			INNER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID
			INNER JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
			
			LEFT OUTER JOIN RequirementUserTxn RU WITH(NOLOCK) ON RU.RequirementID = RM.RequirementID
			LEFT OUTER JOIN UserMaster AMuser WITH(NOLOCK) ON AMuser.UserID = RU.AccountManager
			LEFT OUTER JOIN UserMaster SDMUser WITH(NOLOCK) ON SDMUser.UserID = RU.SDMID
						
			INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
			INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
			INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
			INNER JOIN HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID			
			INNER JOIN OfferAcceptedClientUpdateTxn cupdate WITH(NOLOCK) ON cupdate.OfferAcceptedID = OAT.OfferAcceptedID
			INNER JOIN @TblSelection TS ON TS.SelectionID=S.SelectionID
			WHERE SS.ActionID = 7
				AND MS.ActionTaken = 7
				AND RM.ClientID<>110
				AND HSM.HiringStatusID=1
				AND LEN(CCT.Email)>0
				AND (RVM.IsSendRegularUpdatesToVms=1 OR (ISNULL(RVM.IsSendRegularUpdatesToVms,0)=0 AND CCT.IsEmailSubscribe=1))

			DELETE FROM @TblSend WHERE Comment IS NULL
			
			--SELECT * FROM @TblSend

			DECLARE @TblClientContact AS TABLE(ClientContactTxnID INT,RowNum INT identity)

			INSERT INTO @TblClientContact(ClientContactTxnID)
			SELECT DISTINCT ClientContactTxnID --,Row_Number() OVER(PARTITION BY ClientContactTxnID Order By ClientContactTxnID ASC)RowNum				
			FROM @TblSend
			
			
			DECLARE @TblEmailToCandidate AS TABLE(EmailToCandidateID INT)
			DECLARE @Min INT=1
			DECLARE @Max INT=0
			SELECT @Max=MAX(RowNum) FROM @TblClientContact
			
			WHILE (@Min<=@Max)
				BEGIN
					DELETE FROM @TblEmailToCandidate
					DECLARE @EID INT=0

					DECLARE @ClientContactTxnID INT=0
					DECLARE @tableHTML nvarchar(max)
					DECLARE @Table NVARCHAR(MAX) = ''
					DECLARE @EmailBodyNew VARCHAR(MAX) = ''
					DECLARE @ClientContactName VARCHAR(100) = NULL
					DECLARE @ClientContactEmail VARCHAR(255) = NULL
					DECLARE @AccountManagerEmail VARCHAR(1000) = NULL
					SET @EmailBodyNew=@EmailBody
					SELECT @ClientContactTxnID=ClientContactTxnID,@EmailBodyNew=@EmailBody FROM @TblClientContact WHERE RowNum=@min

					SELECT @ClientContactName=ClientContactName,@ClientContactEmail=ClientContactEmail
					FROM @TblSend WHERE  ClientContactTxnID=@ClientContactTxnID

					SELECT @AccountManagerEmail=STUFF((
                               SELECT ';'+AccountManagerEmail
                               FROM @TblSend WHERE  ClientContactTxnID=@ClientContactTxnID
								ORDER BY ClientContactTxnID DESC
                               FOR XML PATH('')
                                ), 1, 1, '')
					

					SELECT @Table = @Table +'<tr style="background-color: #ffffff;">' +
						'<td style="text-align: left;font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ CandidateName + '</td>' +				
						'<td style="text-align: left;font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf; ">'+ DocumentComplete+ '</td>' +
						'<td style="text-align: left;font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf; ">'+ CriminalComplete + '</td>' +
						'<td style="text-align: left;font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf; ">'+ DrugTestComplete + '</td>' +
						'<td style="text-align: left;font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf; ">'+ EmploymentComplete + '</td>' +
						'<td style="text-align: left;font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf; ">'+ EducationComplete + '</td>' +
						'<td style="text-align: left;font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf; ">'+ Comment + '</td>' +						
						'</tr>'
					FROM @TblSend WHERE  ClientContactTxnID=@ClientContactTxnID
					
					SET @tableHTML =
						N'<table border="1" align="center" cellpadding="2" cellspacing="0" style="width:100%;font-family:arial,helvetica,sans-serif;text-align:center;" >' +
						N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">
						<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Candidate Name</th>
						<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Document</th>
						<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Criminal </th>
						<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Drug Test </th>
						<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Employment</th>
						<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Education </th>
						<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Comments</th>						
						</tr>' + @Table +	N'</table>'
					
					SET @EmailBodyNew=REPLACE(@EmailBodyNew,'#VMSName#',ISNULL(@ClientContactName,''))
					SET @EmailBodyNew=REPLACE(@EmailBodyNew,'#DayName#',DATENAME(WEEKDAY, GETDATE()))
					SET @EmailBodyNew=REPLACE(@EmailBodyNew,'#RecordList#',ISNULL(@tableHTML,''))
					--select @EmailBodyNew
					--SELECT @EmailBodyNew as html,@AccountManagerEmail as AccountManagerEmail,@ClientContactName as ClientContactName,@ClientContactEmail as ClientContactEmail

					INSERT INTO @TblEmailToCandidate EXEC [dbo].[Beta_usp_IU_EmailToCandidate]
											  @FromEmailID = @FromEmailID,
											  @EmailTo = @ClientContactEmail,
											  @EmailSubject = @Subject,
											  @EmailBody = @EmailBodyNew,
											  @EmailSentTypeID = 4,
											  @CandidateID = NULL,
											  @RequirementID = NULL,
											  @UserID = @UserID,
											  @CCTo=@AccountManagerEmail,
											  @BCCTo=NULL,
											  @EmailReceiveFromSvcID = 0,
											  @EmailStatusID = 0,
											  @IsInstantMail = 0,
											  @CompanyID = @CompanyID;
					
					
					select @EID=EmailToCandidateID from @TblEmailToCandidate
					INSERT INTO OfferAcceptedClientCommentEmailTxn(EmialToCandidateID,OfferAcceptedID,CompanyID,SendDate)
					select @EID,OfferAcceptedID,@CompanyID,GETDATE() FROM @TblSend WHERE  ClientContactTxnID=@ClientContactTxnID
					SET @EID=0;
					SET @Min=@min+1
				END

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

