CREATE PROCEDURE [dbo].[Beta_usp_Service_Send_ClientCommentUpdate_Notification_ToVM]
-- =============================================
-- Author:	 Haresh Kyada
-- Create date: 08/09/2021
-- Description: send Client comment update email to Client contact person on requirement level
-- EXEC Beta_usp_Service_Send_ClientCommentUpdate_Notification_ToVM 1,1081,'10949149,10862599,10878634,10808800,10765434,10947079,'
-- =============================================
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 DECLARE @CompanyID INT=1
			 DECLARE @UserID INT=55 --auto generated userID
			 Declare @RoleID INT = 0
			 ,@FromEmail VARCHAR(50) = NULL
			 ,@Subject VARCHAR(150) ='Rangam: On-boarding Status Update for Week';
			 
			 DECLARE @base DATETIME=GETDATE()
			 ,@WeekStartDate VARCHAR(12)
			 ,@WeekEndDate VARCHAR(12)
			 SELECT @WeekStartDate  =convert(varchar(12),  DATEADD(DAY, 2 - DATEPART(WEEKDAY,@base), CAST(@base AS DATE)),101), 
				@WeekEndDate=convert(varchar(12), DATEADD(DAY, 6 - DATEPART(WEEKDAY, @base), CAST(@base AS DATE)),101)
			SET @Subject=@Subject+' ' +@WeekStartDate +' to ' +@WeekEndDate 
			 --Email body
             DECLARE @EmailBody VARCHAR(MAX)= NULL;
             
			 SELECT @EmailBody = ViewContent
             FROM ViewMaster WITH (NOLOCK)
             WHERE ViewPath = '/Views/MailTemplate/ClientCommentUpdateNotification.cshtml'
             AND CompanyID = @CompanyID;
             

             --select the selectionID
			 DECLARE @TblSelection AS TABLE(RowNum INT,SelectionID INT)

			             
			 
			 DECLARE @TblSend AS TABLE(RowNum INT
				,CandidateName VARCHAR(100)
				,RequirementCode VARCHAR(150)
				,RequirementID INT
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
				,RequirementID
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
				,EducationComplete)
             SELECT ROW_NUMBER() OVER (
					ORDER BY S.SelectionID
					) AS RecordNo
				,CM.FirstName + ' ' + ISNULL(CM.LastName, '') AS 'CandidateName'
				,RM.RequirementCode
				,RM.RequirementID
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
					WHEN IsDocumentComplete=4 THEN 'N/A'
					 END
				,CriminalComplete=CASE WHEN IsCriminalComplete=1 THen 'Complete' 
					WHEN IsCriminalComplete=0 THEN 'In-Process'
					WHEN IsCriminalComplete=2 THEN 'Candidate Unresponsive'
					WHEN IsCriminalComplete=3 THEN 'Fail'
					WHEN IsCriminalComplete=4 THEN 'N/A'
					END
				,DrugTestComplete=CASE WHEN IsDrugTestComplete=1 THen 'Complete'
					WHEN IsDrugTestComplete=0 THEN 'In-Process'
					WHEN IsDrugTestComplete=2 THEN 'Candidate Unresponsive'
					WHEN IsDrugTestComplete=3 THEN 'Fail'
					WHEN IsDrugTestComplete=4 THEN 'N/A'
					END
				,EmploymentComplete=CASE WHEN IsEmploymentComplete=1 THen 'Complete'
					WHEN IsEmploymentComplete=0 THEN 'In-Process'
					WHEN IsEmploymentComplete=2 THEN 'Candidate Unresponsive'
					WHEN IsEmploymentComplete=3 THEN 'Fail'
					WHEN IsEmploymentComplete=4 THEN 'N/A'
					END
				,EducationComplete=CASE WHEN IsEducationComplete=1 THen 'Complete'
					WHEN IsEducationComplete=0 THEN 'In-Process'
					WHEN IsEducationComplete=2 THEN 'Candidate Unresponsive'
					WHEN IsEducationComplete=3 THEN 'Fail'
					WHEN IsEducationComplete=4 THEN 'N/A'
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
			WHERE SS.ActionID = 7
				AND MS.ActionTaken = 7
				AND RM.ClientID<>110
				AND HSM.HiringStatusID=1
				AND LEN(CCT.Email)>0
				AND RVM.IsSendRegularUpdatesToVms=1-- OR (ISNULL(RVM.IsSendRegularUpdatesToVms,0)=0 AND CCT.IsEmailSubscribe=1))

			DELETE FROM @TblSend WHERE Comment IS NULL
			
			DECLARE @TblEmailToCandidate AS TABLE(EmailToCandidateID INT)
			DECLARE @Min INT=1
			DECLARE @Max INT=0
			SELECT @Max=MAX(RowNum) FROM @TblSend
			
			WHILE (@Min<=@Max)
				BEGIN
					DELETE FROM @TblEmailToCandidate
					DECLARE @EID INT=0

					DECLARE @ClientContactTxnID INT=0
						,@tableHTML nvarchar(max)
						,@Table NVARCHAR(MAX) = ''
						,@EmailBodyNew VARCHAR(MAX) = ''
						,@ClientContactName VARCHAR(100) = NULL
						,@ClientContactEmail VARCHAR(255) = NULL
						,@AccountManagerEmail VARCHAR(1000) = NULL
						,@RequirementID INT=0
						,@AccountManagerID INT=0
					
					DECLARE @FromEmailID INT=0
						,@Ext VARCHAR(5)=NULL
						,@CurrentUserEmail VARCHAR(255)=NULL
						,@CurrentUserName VARCHAR(50)=''
						,@LoginUserEmail VARCHAR(50)=''
						,@UserCellNo VARCHAR(20)=NULL
						,@UserWorkNo VARCHAR(20)=NULL
					
					SET @EmailBodyNew=@EmailBody
					IF exists (select 1 FROM @TblSend WHERE RowNum=@Min)
					BEGIN
					SELECT @ClientContactName=ClientContactName
						,@ClientContactEmail=ClientContactEmail
						,@RequirementID=RequirementID
						,@Subject=CandidateName +' - Onboarding Status'
						,@ClientContactTxnID=ClientContactTxnID
						,@AccountManagerID=AccountManagerID						
					FROM @TblSend WHERE RowNum=@Min


					SELECT @Ext=Extension
						,@FromEmailID=FM.FromEmailID
						,@CurrentUserEmail=FM.Email
						,@CurrentUserName=UM.DisplayUserName 
						,@LoginUserEmail=um.UserEmail
						,@UserCellNo=um.CellPhone
						,@UserWorkNo=um.WorkPhone
					FROM UserMaster UM WITH(NOLOCK)
					INNER JOIN UserCompanyTxn uct WITH(NOLOCK)
						ON uct.UserID=um.UserID 
					INNER JOIN FromEmailMaster FM WITH(NOLOCK)
						ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1				
					 WHERE UM.UserID=@AccountManagerID 
						AND uct.ClientAccountTypeID=1 
						AND uct.CompanyID=@CompanyID

					
					SELECT @AccountManagerEmail=STUFF((
                               SELECT ';'+AccountManagerEmail
                               FROM @TblSend WHERE  RowNum=@Min
								ORDER BY ClientContactTxnID DESC
                               FOR XML PATH('')
                                ), 1, 1, '')
					
						--Added By sweta for unsubscribe link

					
					DECLARE @qs VARCHAR(500)=NULL,@encoded VARCHAR(500)=NULL,@ActionName VARCHAR(500)=NULL
					DECLARE @SiteUrl VARCHAR(500),@UnsubscribeUrl varchar(500)


					SELECT @SiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@CompanyID AND KeyText='SiteURL'
					SET @ActionName = '/Acknowledge/UnsubscribeVendorForUpdates?sp=';	

					IF (@ClientContactTxnID IS NOT NULL AND @ClientContactTxnID>0)
						BEGIN
							SET @qs = 'cID='+ LTRIM(RTRIM(STR(@ClientContactTxnID)))
						END
					IF(@RequirementID IS NOT NULL AND @RequirementID > 0)
						BEGIN
							SET @qs = @qs+'&rID='+ LTRIM(RTRIM(STR(@RequirementID)))
						END

					--SET @encoded=dbo.UrlEncode([dbo].[Encrypt](@qs,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))
					--SET @encoded=[dbo].[AESEncrypt](@qs)
					SET @encoded=dbo.UrlEncode([dbo].[AESEncrypt](@qs))
					SET @UnsubscribeUrl=@SiteUrl+@ActionName+@encoded

					
					SELECT @Table = @Table +'<tr style="background-color: #ffffff;">' +
						'<td style="text-align: left;font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ CandidateName + '</td>' +				
						'<td style="text-align: left;font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf; ">'+ DocumentComplete+ '</td>' +
						'<td style="text-align: left;font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf; ">'+ CriminalComplete + '</td>' +
						'<td style="text-align: left;font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf; ">'+ DrugTestComplete + '</td>' +
						'<td style="text-align: left;font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf; ">'+ EmploymentComplete + '</td>' +
						'<td style="text-align: left;font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf; ">'+ EducationComplete + '</td>' +
						+'</tr><tr style="background-color: #ffffff;"><td colspan="6" style="text-align: left;font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf; ">'+ Comment + '</td></tr>' 						
						
					FROM @TblSend WHERE  RowNum=@Min
					
					SET @tableHTML =
						N'<table border="1" align="center" cellpadding="2" cellspacing="0" style="width:100%;font-family:arial,helvetica,sans-serif;text-align:center;" >' +
						N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">
						<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Candidate Name</th>
						<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Document</th>
						<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Criminal </th>
						<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Drug Test </th>
						<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Employment</th>
						<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Education </th>						
						</tr>' + @Table +	N'</table>'
					
					SET @EmailBodyNew=REPLACE(@EmailBodyNew,'#VMSName#',ISNULL(@ClientContactName,''))
					SET @EmailBodyNew=REPLACE(@EmailBodyNew,'#DayName#',DATENAME(WEEKDAY, GETDATE()))
					SET @EmailBodyNew=REPLACE(@EmailBodyNew,'#RecordList#',ISNULL(@tableHTML,''))
					
					SET @EmailBodyNew=REPLACE(@EmailBodyNew,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))
					SET @EmailBodyNew=REPLACE(@EmailBodyNew,'#UserEmail#',ISNULL(@CurrentUserEmail,''))
					SET @EmailBodyNew=REPLACE(@EmailBodyNew,'#UserName#',ISNULL(@CurrentUserName,''))
					SET @EmailBodyNew=REPLACE(@EmailBodyNew,'#Unsubscribe#',ISNULL(@UnsubscribeUrl,''))


					SELECT @EmailBodyNew AS html
						,@AccountManagerEmail AS AccountManagerEmail
						,@ClientContactName AS ClientContactName
						,@ClientContactEmail AS ClientContactEmail
					
					INSERT INTO @TblEmailToCandidate EXEC [dbo].[Beta_usp_IU_EmailToCandidate]
											  @FromEmailID = @FromEmailID,
											  @EmailTo = @ClientContactEmail,
											  @EmailSubject = @Subject,
											  @EmailBody = @EmailBodyNew,
											  @EmailSentTypeID = 4,
											  @CandidateID = NULL,
											  @RequirementID = NULL,
											  @UserID = @AccountManagerID,
											  @CCTo=@AccountManagerEmail,
											  @BCCTo='haresh@rangam.com;vishmayshah@rangam.com;bhaveshrabari@rangam.com',
											  @EmailReceiveFromSvcID = 0,
											  @EmailStatusID = 0,
											  @IsInstantMail = 0,
											  @CompanyID = @CompanyID;
					
					
					SELECT @EID=EmailToCandidateID from @TblEmailToCandidate
					INSERT INTO OfferAcceptedClientCommentEmailTxn(EmialToCandidateID,OfferAcceptedID,CompanyID,SendDate)
					SELECT @EID,OfferAcceptedID,@CompanyID,GETDATE() FROM @TblSend WHERE RowNum=@Min
					SET @EID=0;
					END
					SET @Min=@min+1;

					END

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

