CREATE PROCEDURE [dbo].[Beta_usp_Service_Redeployment_Notification_ToCandidate] 

/*
Author		: Haresh Kyada
Created On	: 10/06/2021
Description	: notify candidate to opt in for redepoyment
*/
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			
			 DECLARE @CompanyID TINYINT = 1
             DECLARE @EmailBody VARCHAR(MAX)= NULL;
             DECLARE @FromEmailID INT= 1 --rangam cares
             DECLARE @UserID INT=55

             DECLARE @Subject VARCHAR(250)='Please Opt-in for redepoyment';
             
			 DECLARE @SourceProsUrl VARCHAR(500)= NULL;             
             SELECT @SourceProsUrl=KeyValue FROM AppConfig WHERE KeyText='SiteURL.Old' AND CompanyID = @CompanyID
			 SELECT @EmailBody = ViewContent
					,@Subject=ViewName
                    FROM ViewMaster WITH (NOLOCK)
                    WHERE ViewPath = '/Views/MailTemplate/RedeploymentOptIn.cshtml'
                          AND CompanyID = @CompanyID;
			 
			
			DECLARE @Result TABLE(RowNum INT,CandidateID INT,FirstName VARCHAR(50),Email VARCHAR(255),ClientName VARCHAR(100),EmploymentExpectedEndDate VARCHAR(12),cnt int)
             
			INSERT INTO @Result(RowNum,CandidateID,FirstName,Email,ClientName,EmploymentExpectedEndDate,cnt)			
			SELECT ROW_NUMBER() OVER ( ORDER BY S.SelectionID ASC) AS 'Rownum'			
				,CM.CandidateID
				,CM.FirstName
				,CM.Email
				,CLM.ClientName
				,ISNULL(CONVERT(VARCHAR(10),a.EmploymentExpectedEndDate,101),'--') as EmploymentExpectedEndDate
				,cnt				
			FROM Selection S WITH(NOLOCK)
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
				INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
				LEFT JOIN Beta_vw_Candidate_Flags cFlags WITH(NOLOCK) ON cFlags.CandidateID = S.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID= S.RequirementID
				INNER JOIN ClientMaster ClM WITH(NOLOCK) ON CLM.ClientID= RM.ClientID
				
				INNER JOIN OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID
				INNER JOIN Employment Emp WITH(NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID
				LEFT JOIN (SELECT ETTxn.CandidateID,COUNT(0) cnt FROM 
					EmailToCandidateTxn ETTxn WITH(NOLOCK) 
					LEFT JOIN EmailToCandidate ETC WITH(NOLOCK) ON ETC.EmailToCandidateID=ETTxn.EmailToCandidateID 
					WHERE ETC.EmailSentTypeID=16 AND ETC.CompanyID=1
					GROUP BY ETTxn.CandidateID
				)EmailReminder ON EmailReminder.CandidateID=CM.CandidateID
				INNER JOIN EmploymentProjectStatusDetail  EWCL 
					WITH(NOLOCK) ON EWCL.EmploymentOATXNID = Etxn.EmploymentOATXNID
				INNER JOIN EmploymentProjectStatusMaster EPSM WITH(NOLOCK) ON 
					 EPSM.EmploymentProjectStatusMasterID=EWCL.EmploymentProjectStatusMasterID 
				LEFT OUTER JOIN (
						SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
						RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
						FROM EmploymentEnd 	
						) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID	AND destrank=1			
			WHERE S.CompanyID=@CompanyID AND EWCL.EmploymentProjectStatusMasterID in (1,10,11)
				AND a.EmploymentExpectedEndDate>=DATEADD(day,DATEDIFF(day,0,GETDATE()),0)
				AND  a.EmploymentExpectedEndDate<=DATEADD(day,45,GETDATE())
				AND (DATEDIFF(DAY,GETDATE(),a.EmploymentExpectedEndDate)=45 OR (DATEDIFF(DAY,GETDATE(),a.EmploymentExpectedEndDate)=38 AND cnt=1))
				AND RM.ClientID<>110
				AND ISNULL(cFlags.IsTalentShowcase,0)=0
			ORDER BY CAST(a.EmploymentExpectedEndDate as DATE)

			
			DECLARE @Min INT=1,@Max INT=0
			SELECT @Max=COUNT(0) FROM @Result

			DECLARE @bodyMsg nvarchar(max)
			
			DECLARE @tableHTML nvarchar(max)
			DECLARE @Table NVARCHAR(MAX) = ''
			IF (SELECT COUNT(1) FROM @Result) > 0
				BEGIN
					SELECT @Table = @Table +'<tr style="background-color: #ffffff;">' +
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a target="_blank" href="'+ @SourceProsUrl+'en-us/Front/Candidate/Details/'+LTRIM(RTRIM(STR(CandidateID)))+ '">'+ FirstName+ '</a></td>' +
						'</tr>'
					FROM @Result
			
					SET @tableHTML =
						N'<table border="1"align="center" cellpadding="2" cellspacing="0" style=”color:purple;font-family:arial,helvetica,sans-serif;text-align:center;" >' +
						N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Conusltant Name</th>
						</tr>' + @Table +	N'</table>'
				
					SELECT @tableHTML as html
				END
			WHILE(@Min<=@Max)
				BEGIN
					IF(@EmailBody IS NOT NULL)
                        BEGIN
							DECLARE @CandidateID INT=0
							DECLARE @OfferAcceptedID INT=0
                            DECLARE @CandidateName VARCHAR(250)='';
							DECLARE @EmailTo VARCHAR(255)='';
							DECLARE @EmailText VARCHAR(MAX)
							DECLARE @SiteUrlIn VARCHAR(500) = NULL 
							DECLARE @ClientName VARCHAR(1000)='client';	
							DECLARE @EndDate VARCHAR(255)='';
							DECLARE @cnt INT=0
							SELECT @CandidateID=CandidateID
								,@CandidateName=FirstName
								,@ClientName=ClientName
								,@EmailTo=Email
								,@EndDate=EmploymentExpectedEndDate
								,@cnt=cnt
							FROM @Result WHERE RowNum=@Min
							
							DECLARE @qs VARCHAR(500)=NULL,@encoded VARCHAR(500)=NULL						
							
							SET @SiteUrlIn=@SourceProsUrl+'Acknowledge/OptIn?key=';
							SET @qs='cID='+LTRIM(RTRIM(STR(@CandidateID)))							
							
							--SELECT @encoded=dbo.UrlEncode([dbo].[Encrypt](@qs,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))
							--SELECT @encoded=[dbo].[AESEncrypt](@qs)
							SELECT @encoded=dbo.UrlEncode([dbo].[AESEncrypt](@qs))	
							
							SET @SiteUrlIn=@SiteUrlIn+@encoded
														
                            SET @EmailText = @EmailBody;
                            
                            SET @EmailText = REPLACE(@EmailText, '#CandidateName#', ISNULL(@CandidateName, ''));
							SET @EmailText = REPLACE(@EmailText, '#pageLink#', ISNULL(@SiteUrlIn, '#'));
                            SET @EmailText = REPLACE(@EmailText, '#ClientName#', ISNULL(@ClientName, 'client'));
							SET @EmailText = REPLACE(@EmailText, '#EndDate#', ISNULL(@EndDate, ''));
							
							IF(@cnt=1)
								BEGIN
									SET @Subject='Reminder: '+@Subject
								END

							EXEC [dbo].[Beta_usp_IU_EmailToCandidate]
                                  @FromEmailID = @FromEmailID,
                                  @EmailTo = @EmailTo,
                                  @EmailSubject = @Subject,
                                  @EmailBody = @EmailText,
                                  @EmailSentTypeID = 16,
                                  @CandidateID = @CandidateID,
                                  @RequirementID = 0,
                                  @UserID = @UserID,
                                  @EmailReceiveFromSvcID = 0,
                                  @EmailStatusID = 0,
                                  @IsInstantMail = 0,
                                  @CompanyID = @CompanyID;
                         END;
					SET @Min=@Min+1
				END

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

