

-- =============================================
-- Author:		nikita
-- Create date: 28-12-2015
-- Description:Insert EmailReceiveFromSvc Related table data
-- 	Parameters	:	Exec [usp_Service_InsertEmailReceiveFromSvc] 
-- Change Desc : Task ID : 1462 
-- =============================================
CREATE PROCEDURE [dbo].[usp_Service_InsertEmailReceiveFromSvc]
	-- Add the parameters for the stored procedure here		
	   @EmailTo VARCHAR(max)
	  ,@EmailFrom VARCHAR(255)
	  ,@EmailSubject VARCHAR(500)
	  ,@EmailBody VARCHAR(max)
	  ,@BodyType BIT = 1
	  ,@EmailReceiveDate DATETIME = NULL
	  ,@EmailFolderName VARCHAR(500)	
	  ,@CCTo NVARCHAR(MAX) = NULL
	  ,@BCCTo NVARCHAR(MAX) = NULL
	  ,@RequirementCode VARCHAR(100) = NULL     	  
	  ,@EmailToCandidateTxnID INT = 0
	  ,@RequirementID INT = 0	  
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from		
		SET NOCOUNT ON;

		IF PATINDEX('%CANDIDATE REPRESENTATION AGREEMENT FORM%',@EmailSubject) >= 1 OR PATINDEX('%Pfizer RTR%',@EmailSubject) >= 1   
		  BEGIN

			  IF ((@RequirementID = 0 OR @RequirementID IS NULL) AND (@RequirementCode IS NULL OR LTRIM(@RequirementCode)  = '') AND PATINDEX('%Pfizer RTR%',@EmailSubject) >= 1)
					BEGIN
					   SELECT TOP 1 @RequirementID = RequirementMaster.REQUIREMENTID, @RequirementCode = RequirementMaster.RequirementCode 
							  FROM dbo.RequirementMaster 
							 WHERE RequirementMaster.ClientID = 106 AND RequirementMaster.ClientJobCode IS NOT NULL AND CHARINDEX(RequirementMaster.ClientJobCode, @EmailSubject) >= 1
					END

			 IF @EmailFrom = 'staffing@sourcepros.com' OR @EmailFrom = 'staffing@rangam.com'
				BEGIN
				    IF (@CCTo IS NOT NULL and @CCTo!='')
					   BEGIN
						  SET @EmailFrom = @CCTo
					   END
				END 
		  END 

		DECLARE @emailFolderID INT
				,@FromEmailID INT = NULL
				,@EmailReceiveFromSvcID INT = 0
				,@ProcessFlag BIT = 0				
				,@CandidateID INT = 0
				,@VendorID INT = 0
				,@ProFileCreationFlag INT = 0

		SELECT @FromEmailID = FromEmailID 
		FROM FromEmailMaster WITH(NOLOCK) 
		WHERE LOWER(Email) = LOWER(@EmailTo)		

		SELECT @emailFolderID = EmailFolderID
		FROM EmailReceiveFromSvcFolderFilter 
		WHERE @EmailFrom like '%'+FolderFilterText+'%'
			OR @EmailSubject like '%'+FolderFilterText+'%'
			OR @EmailFolderName like '%'+FolderFilterText+'%'				

		--IF SELECT * FROM @EmailSubject where @EmailSubject like '%Undeliverable%'

		IF @emailFolderID = NULL 
			BEGIN
				-- SET DEFAULT @emailFolderID/name as "Inbox" 
				SET @emailFolderID = 43 
				--(SELECT EmailFolderID 
				--						FROM EmailFolderMaster 
				--						WHERE EmailFolderName = 'Inbox')
			END
		IF CHARINDEX('Undeliverable',@EmailSubject) > 0
			OR 'MAILER-DAEMON@monster.com' = @EmailFrom
			BEGIN
				SET @emailFolderID = 21
			END
		
		ELSE IF @EmailFrom = 'routeresume@dice.com'
			BEGIN
				SET @emailFolderID = 16
			END
		ELSE IF @EmailFrom = 'route@monster.com'
			BEGIN
				SET @emailFolderID = 4
			END
		ELSE IF @EmailFrom = 'support@ziprecruiter.com'
			BEGIN
				SET @emailFolderID = 25
			END
		ELSE IF @EmailFrom = 'job-apps@linkedin.com'
			BEGIN
				SET @emailFolderID = 51
			END
		INSERT INTO EmailReceiveFromSvcMaster 
		(	
		EmailTo, 
		EmailFrom,
		EmailSubject,
		EmailBody,
		BodyType,
		EmailActualDate,
		EmailReceiveDate,						
		EmailFolderID,
		FromEmailID,
		CompanyID
		)
		VALUES		
		(
		@EmailTo,
		@EmailFrom,
		@EmailSubject,
		@EmailBody,
		@BodyType,
		GETDATE(),
		CONVERT(DATETIME, @EmailReceiveDate, 101),						
		@emailFolderID,
		@FromEmailID,
		1
		)
		SET @EmailReceiveFromSvcID = IDENT_CURRENT('EmailReceiveFromSvcMaster')	

		IF(@EmailReceiveFromSvcID<>0)
			BEGIN					
				--CC
				IF(@CCTo IS NOT NULL and @CCTo!='')
					BEGIN
						INSERT INTO [dbo].[EmailReceiveFromSvcCC]
						( 
						[EmailReceiveFromSvcID]
						,[CCTo]
						)  
						VALUES 
					   (            
						@EmailReceiveFromSvcID 
						,@CCTo
					   ) 				
					END
			
				--BCC
				IF(@BCCTo IS NOT NULL and @BCCTo!='')
					BEGIN
						INSERT INTO [dbo].[EmailReceiveFromSvcBCC]
						( 
						[EmailReceiveFromSvcID]
						,[BCCTo]
						)  
						VALUES 
						(            
						@EmailReceiveFromSvcID 
						,@BCCTo
						) 
					END
			
				--ProcessFlag
				--Process flag - relates to reply(Re: or RE:) of candidate. Whether candidate has replied or not.
                --If replied save record in process flag table.
				IF(@EmailSubject IS NOT NULL and @EmailSubject!='')
					BEGIN
						IF(Upper(@EmailSubject) like '%RE:%')
							BEGIN
								SET @ProcessFlag=1
							END

						IF(@ProcessFlag<>0)
							BEGIN
								INSERT INTO [dbo].[EmailReceiveFromSvcProcessFlag]
								( 
								[EmailReceiveFromSvcID]
								,[ProcessFlag]
								)  
								VALUES 
								(            
								@EmailReceiveFromSvcID 
								,@ProcessFlag
								) 
							END			
					END
			
				--Requirement

				IF @RequirementID IS NOT NULL AND @RequirementID <> 0
					BEGIN
						INSERT INTO [dbo].[EmailReceiveFromSvcRequirement]
										( 
										[EmailReceiveFromSvcID]
										,[RequirementID]
										)  
										VALUES 
										(            
										@EmailReceiveFromSvcID 
										,@RequirementID
										) 
					END
				ELSE
					BEGIN
						IF(@RequirementCode IS NOT NULL and @RequirementCode!='')
							BEGIN				
								SELECT Top 1 @RequirementID = RequirementID 
								FROM RequirementMaster
								WHERE UPPER(REPLACE(RequirementCode, space(1), '')) = UPPER(REPLACE(@RequirementCode, space(1), ''))			

								IF(@RequirementID<>0)
									BEGIN
										INSERT INTO [dbo].[EmailReceiveFromSvcRequirement]
										( 
										[EmailReceiveFromSvcID]
										,[RequirementID]
										)  
										VALUES 
										(            
										@EmailReceiveFromSvcID 
										,@RequirementID
										) 
									END
							END
					END
				--Candidate	and Vendor	
				IF(@EmailFrom IS NOT NULL and @EmailFrom!='')
					BEGIN			 
						SELECT Top 1 @CandidateID = CandidateID 
						FROM CandidateMaster
						WHERE lower(Email) = lower(@EmailFrom)	
						--Candidate
						IF(@CandidateID<>0)
							BEGIN
								INSERT INTO [dbo].[EmailReceiveFromSvcCandidate]
								( 
								[EmailReceiveFromSvcID]
								,[CandidateID]
								)  
								VALUES 
								(            
								@EmailReceiveFromSvcID 
								,@CandidateID
								) 

								UPDATE CandidateMaster SET VerifiedByEmail = 1 where CandidateID = @CandidateID 

							END
						ELSE
							BEGIN				
								SELECT Top 1 @VendorID = VendorID 
								FROM VendorMaster
								WHERE lower(Email) = lower(@EmailFrom)	
								--Vendor
								IF(@VendorID<>0)
									BEGIN
										INSERT INTO [dbo].[EmailReceiveFromSvcVendor]
										( 
										[EmailReceiveFromSvcID]
										,[VendorID]
										)  
										VALUES 
										(            
										 @EmailReceiveFromSvcID 
										,@VendorID
										) 
									END
							END	
					END		
			
				--EmailSendReceiveTxn always status=Re:
				IF(@EmailToCandidateTxnID<>0)
					BEGIN
						INSERT INTO [dbo].[EmailSendReceiveTxn]
						( 
						 [EmailReceiveFromSvcID]
						,[EmailToCandidateTxnID]
						,[EmailStatusID]
						,[EmailSendRcvTxnDate]
						)  
						VALUES 
						(            
						 @EmailReceiveFromSvcID 
						,@EmailToCandidateTxnID
						,1
						,GETDATE()
						) 
					END

				--Ack flag will be false while receiving email from service
                --Update Ack flag as true when user will read email from SourcePros Email Inbox.
				INSERT INTO EmailReceiveFromSvcACKFlag
				(
				EmailReceiveFromSvcID,
				AcknowledgeFlag
				)
				VALUES
				(
				@EmailReceiveFromSvcID,
				0
				)

				--ProfileCreation
				--if EmailFrom contains @EmailFromTab(Field:email) 
				--and EmailBody contains @EmailFromTab(Field:bodytag) 
				--(Enter data in profile creation)
				IF(@EmailFrom IS NOT NULL and @EmailFrom!='')
					BEGIN
						DECLARE @EmailFromTab table
						(
						email  varchar(100),
						bodytag varchar(100)
						)
						INSERT INTO @EmailFromTab   
						VALUES
							--('proveitresults@kenexa.com',null)
							('hotjobs-admin@yahoo-inc.com','Forwarded Resume')
							,('staffing@rangam.com','jobcircle.com')
							,('route@monster.com',null)
							,('routeresume@dice.com',null)
							,('ForwardResume@Site.Careerbuilder.com',null)
							,('ForwardResume@Site.Careerbuilder.co.in',null)

						SELECT @ProFileCreationFlag = count(0) 
						FROM @EmailFromTab 
						WHERE @EmailFrom IN (email) 
							AND (bodytag IS NULL OR (bodytag IS NOT NULL 
												AND @EmailBody like '%'+bodytag+'%')
							)

						IF(@ProFileCreationFlag>0)
							BEGIN
								INSERT INTO [dbo].[ProfileCreationFromEmailRcvSvr]
								( 
								[EmailReceiveFromSvcID],
								[IsProfileCreated]
								)  
								VALUES 
								(            
								@EmailReceiveFromSvcID ,
								0
								) 
							END

						ELSE IF(@EmailFrom='noreply@glassdoor.com')
							BEGIN
								INSERT INTO ProfileCreationFromAttachmentEmailRcvSvr
									(EmailReceiveFromSvcID,IsProfileCreated)
								VALUES(
									@EmailReceiveFromSvcID,
									0
								)
							END

						--====== Kenexa test result email mapping with candidate ==========--
					
						ELSE IF(@EmailFrom='Proveitresults@Kenexa.com')
							BEGIN
								
								--Extarct Phone
								DECLARE @Pattern varchar(250)
								SET @Pattern = '\b[0-9]{10}' 
								
								DECLARE @Table TABLE (ranks int,phone varchar(50))
								
								INSERT INTO @Table
								SELECT RANK() OVER (ORDER BY [index]) AS Ranks,  
								value FROM 
								 dbo.Regexpmatches(isnull(@EmailBody,''), @Pattern)
					
								--Email Extract
								DECLARE @CandidateEmail VARCHAR(255)
								DECLARE @EmailResult VARCHAR(MAX)
								SELECT @EmailResult=dbo.udf_StripHTML(@EmailBody)
								IF(CHARINDEX('@', @EmailResult))>0
									BEGIN
										SELECT @CandidateEmail= STUFF(SUBSTRING(@EmailResult,1,CHARINDEX(' ',@EmailResult,CHARINDEX('@', @EmailResult))-1),1, 
										CHARINDEX('@', @EmailResult) - CHARINDEX(' ',
										REVERSE(SUBSTRING(@EmailResult,1,CHARINDEX('@', @EmailResult)-1))),'')

										IF(@CandidateEmail IS NOT NULL and @CandidateEmail!='')
											BEGIN
												SELECT @CandidateID=CandidateID from CandidateMaster WITH(NOLOCK)
												WHERE Email=@CandidateEmail												
												IF(@CandidateID>0 AND 
													NOT EXISTS(SELECT 1 FROM EmailReceiveFromSvcCandidate WITH(NOLOCK)
														WHERE [EmailReceiveFromSvcID]=@EmailReceiveFromSvcID AND CandidateID=@CandidateID 
													))
													BEGIN 
														INSERT INTO [dbo].[EmailReceiveFromSvcCandidate]
															( 
															[EmailReceiveFromSvcID]
															,[CandidateID]
															,[IsTestResultEmail])
														VALUES 
															(            
															@EmailReceiveFromSvcID 
															,@CandidateID
															,0
															) 
														--	INSERT INTO CandidateTestResult(TestResult,Rating,Comment,CandidateID)
														--VALUES(@EmailBody,NULL,NULL,@CandidateID) 
													END
											END
									END
								ELSE
									BEGIN
										IF (SELECT COUNT(0) FROM  @Table)>0
											BEGIN
												DECLARE @Mobile VARCHAR(20)
												DECLARE @Home VARCHAR(20)

												SELECT @Mobile=phone FROM @Table WHERE ranks=2
												IF (@Mobile IS NOT NULL AND @Mobile!='')
													BEGIN
														SELECT  @CandidateID =candidateID FROM CandidateMaster WITH(NOLOCK)
															WHERE Mobile=@Mobile
														IF(@CandidateID>0 AND 
															NOT EXISTS(SELECT 1 FROM EmailReceiveFromSvcCandidate WITH(NOLOCK)
																WHERE [EmailReceiveFromSvcID]=@EmailReceiveFromSvcID AND CandidateID=@CandidateID 
															))
															BEGIN 
																INSERT INTO [dbo].[EmailReceiveFromSvcCandidate]
																	( 
																	[EmailReceiveFromSvcID]
																	,[CandidateID]
																	,[IsTestResultEmail]
																	)  
																VALUES 
																	(            
																	@EmailReceiveFromSvcID 
																	,@CandidateID
																	,0
																	) 
																	INSERT INTO CandidateTestResult(TestResult,Rating,Comment,CandidateID)
														VALUES(@EmailBody,NULL,NULL,@CandidateID) 
															END
													END
											END
									END

							END


				--====== End of Kenexa Test result mapping
					END
				--Remove below 2 tables from database. We are not using.
				--EmailReceiveFromSvcTextBody
				--EmailReceiveFromSvcTitle

				



		END
		SELECT @EmailReceiveFromSvcID	
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

