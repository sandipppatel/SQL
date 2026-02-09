
CREATE PROCEDURE [Usp_RTN_CandidateApplyWithoutRegistration]
--================================================
--	Author		: Sandip Patel
--	Created On	: 09/01/2018
--	Description	: Apply Without Regitration from RTN App.

/*
	Parameters	: EXEC [dbo].[Usp_RTN_CandidateApplyWithoutRegistration]
					   @Email          = 'tt@tt.tt',
					   @CandidateName = 'tt tt',
					   @RequirementID  = 47364 
*/
-- Revised - Toseef - 12/05/2023 - Added CountryID CAB-9157
--================================================
@Email         VARCHAR(255)   = NULL,
@CountryID  INT            = 1,
@RequirementID INT            = 0,
@MediaName      VARCHAR(300)   = NULL, --@MediaName
@FileExtension VARCHAR(10)    = NULL,
@MediaType      VARCHAR(255)   = NULL, --@MediaType
@MediaContent   VARBINARY(MAX) = null, --@MediaContent
@Phone		 VARCHAR(15)  = NULL,
@IsCallBack Bit  = 0
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             DECLARE @RCICandidateID INT, @ID INT= 0;
		    DECLARE @CandidateID int = 0,  @CandidateName VARCHAR(101)   = ''
             IF @Email IS NULL
                OR @Email = ''
                 BEGIN
                     SELECT *
                     FROM DBO.UDF_GetSPStatusAndMessage(0, 20);
                     RETURN;
                 END;
		    ELSE 
			  BEGIN
			  	IF EXISTS (SELECT 1 FROM CandidateMaster CM WITH(NOLOCK) 
					   INNER JOIN VW_HiredCandidateList HC WITH(NOLOCK) ON CM.CandidateID = HC.CandidateID  
					   WHERE CM.Email = LTRIM(RTRIM(@Email)))
				    BEGIN
					   SELECT *
					   FROM DBO.UDF_GetSPStatusAndMessage(0, 77);
					   RETURN ;
				    END 
				IF EXISTS (SELECT 1 FROM [CandidateRequirementActivityTxn] CRA WITH(NOLOCK) 
					   INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = CRA.CandidateID  
					   WHERE CM.Email = LTRIM(RTRIM(@Email))
					   AND CRA.RequirementID = @RequirementID
					   AND JobActivityTypeID = 1)
				    BEGIN
					   SELECT *
					   FROM DBO.UDF_GetSPStatusAndMessage(0, 213);
					   RETURN;
				    END
			  END
		    	 
		    DECLARE @CreatedOrModifiedBy INT=
                                     (
                                         SELECT TOP 1 UserID
                                         FROM UserMaster
                                         WHERE DisplayUserName = 'RTN'
                                     ); 
			 SET @CandidateName = substring(LTRIM(RTRIM(@Email)), 0, charindex('@',LTRIM(RTRIM(@Email))))

             IF @Email IS NOT NULL
                AND @Email <> ''
                AND NOT EXISTS
             (
                 SELECT 1
                 FROM CandidateMaster
                 WHERE Email = @Email
             )
                 BEGIN
                     BEGIN TRANSACTION;
                     IF NOT EXISTS
                     (
                         SELECT 1
                         FROM RCICandidate WITH (NOLOCK)
                         WHERE Email = @Email
                     )
                         BEGIN
                             INSERT INTO dbo.RCICandidate
                             (Email,
                              FileContent,
                              FileType,
                              FileExtension,
                              FileName,
                              CreatedDate
                             )
                             VALUES
                             (@Email,
                              @MediaContent,
                              @MediaType,
                              @FileExtension,
                              RTRIM(LTRIM(REPLACE(@MediaName, ',', ''))),
                              GETDATE()
                             );
                             SET @RCICandidateID = IDENT_CURRENT('RCICandidate');
                         END;
                     IF @RequirementID IS NOT NULL
                        OR @RequirementID <> 0 
                         BEGIN
                             IF NOT EXISTS
                             (
                                 SELECT 1
                                 FROM RCICandidateTxn WITH (NOLOCK)
                                 WHERE RCICandidateID = @RCICandidateID
                                       AND RequirementID = @RequirementID
                             )
                                AND EXISTS
                             (
                                 SELECT 1
                                 FROM RequirementMaster WITH (NOLOCK)
                                 WHERE RequirementID = @RequirementID
                             )--check FK
                                AND EXISTS
                             (
                                 SELECT 1
                                 FROM RCICandidate WITH (NOLOCK)
                                 WHERE RCICandidateID = @RCICandidateID
                             )--check FK
                                 BEGIN
                                     INSERT INTO dbo.RCICandidateTxn
                                     (RCICandidateID,
                                      RequirementID
                                     )
                                     VALUES
                                     (@RCICandidateID,
                                      @RequirementID
                                     );
                                 END;
                             ELSE
                                 BEGIN
                                     SELECT *
								    FROM DBO.UDF_GetSPStatusAndMessage(0, 213);
                                     IF @@TRANCOUNT > 0
                                         BEGIN
                                             ROLLBACK TRANSACTION;
                                         END;
                                     RETURN;
                                 END;
                         END;
                     IF @Email IS NOT NULL
                        AND @Email <> ''
                         BEGIN
                             INSERT INTO [dbo].[CandidateMaster]
                             (  Email,
                                ProfileUpdatedOn,
                                CreatedDate,
                                IsRAR,
						        CreatedBy,
						        FirstName, 
						        LastName,
						        Mobile,
                                CountryID
                             )
                             VALUES
                             (RTRIM(LTRIM(LOWER(@Email))),
                              GETDATE(),
                              GETDATE(),
                              0,
						@CreatedOrModifiedBy,
						SUBSTRING(@CandidateName, 0, CHARINDEX(' ', @CandidateName)),
						substring(@CandidateName,   Charindex(' ', @CandidateName)+1 , Len(@CandidateName) - Charindex(' ', @CandidateName)+1),
						@Phone,
                        @CountryID
                             );
                             SET @ID = IDENT_CURRENT('CandidateMaster');
                             IF @ID > 0
                                 BEGIN
                                     --ADD/UPDATE/DEL CANDIDATEPORTAL
                                     IF NOT EXISTS
                                     (
                                         SELECT 1
                                         FROM CandidatePortal WITH (NOLOCK)
                                         WHERE CandidateID = @ID
                                     )
                                         BEGIN  ----- Select * from [CandidatePortal]
                                             INSERT INTO [DBO].[CandidatePortal]
                                             (PortalName,
                                              PortalNameID,
                                    PORTALRESUMEID,
                                              CANDIDATEID,
                                              CreatedDate,
									 CreatedBy
                                             )
                                             VALUES
                                             ('RTN',
                                              21,
                                              'Candidate Registered by RTN',
                                              @ID,
                                              GETDATE(),
									 @CreatedOrModifiedBy
                                             );
                                         END;
							 
							  IF @IsCallBack = 1
								BEGIN
								    INSERT INTO CandidateFlag(CandidateID,FlagID,Comment,CompanyID,CreatedDate)
								    VALUES (@ID, 
									   (Select top 1 FlagID from FlagMaster where FlagName = 'Call-Back Approval' ),
									   'Would you like to be contacted by the recruiter?',
									   1,
									   GETDATE()
									   )
								END 
                                 END;
                             IF @ID > 0
                                AND @MediaContent <> ''
                                AND @MediaContent IS NOT NULL
                                 BEGIN
                                    
                                     IF(NOT EXISTS
                                       (
                                           SELECT 1
                                           FROM [dbo].SubmissionResume SR WITH (NOLOCK)
                                                INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = sr.ResumeID
                                           WHERE cr.CandidateID = @ID
                                       ))
                                         BEGIN
                                             INSERT INTO [dbo].SubmissionResume
                                             (CandidateID,
                                              [FileName],
                                              FileExtension,
                                              FileType,
                                              FileContent,
                                              CreatedBy,
                                              CreatedDate,
                                              ModifiedBy,
                                              ModifiedDate
                                             )
                                             VALUES
                                             (@ID,
                                              REPLACE(@MediaName, ',', ''),
                                              @FileExtension,
                                              @MediaType,
                                              @MediaContent,
                                              @CreatedOrModifiedBy,
                                              GETDATE(),
                                              @CreatedOrModifiedBy,
                                              GETDATE()
                                             );
                                         END;
                                 END;

                         END;		 
                     COMMIT TRANSACTION;
				 SET @CandidateID = @ID
                 END;

           IF EXISTS
             (
                 SELECT 1
                 FROM CandidateMaster
                 WHERE Email = @Email
             )
                 BEGIN

				 BEGIN TRANSACTION;
				    SELECT top 1 @CandidateID = CandidateID FROM CandidateMaster WHERE Email = @Email

					   IF @CandidateID > 0 and @RequirementID > 0 
						  BEGIN
							 INSERT INTO [dbo].[CandidateRequirementActivityTxn]
									  ([CandidateID]
									  ,[RequirementID]
									  ,[JobActivityTypeID]
									  ,[JobActivityDate])
								    VALUES
									  (@CandidateID
									  ,@RequirementID
									  ,1
									  ,Getdate());

							 

									   --select 'test assessment'
									   EXEC [dbo].[Usp_RTN_Assessment]   @RequirementIDs  = @RequirementID
									    ,@CandidateIDs = @CandidateID
									    ,@UserID  = @CreatedOrModifiedBy
									    ,@AccountType = 1 
									    ,@PriorityID = 4
							   
						   END
                     COMMIT TRANSACTION;

                 END;

             IF @@TRANCOUNT = 0
			 BEGIN
				    ------/------ Email Send to Candidate, When he can apply on jab without registration.
					EXEC [dbo].[Usp_RTN_SendMail] @EmailTo = @Email, @EmailTemplateID = 62, @RequirementID = @RequirementID, @CandidateID= @CandidateID

					------------ Email Send to Rangam, When candidate can apply on jab without registration.
					DECLARE @ToEmailList varchar(250) = 'sandippatel@rangam.com'
					
					--(SELECT TOP 1 UM.UserEmail from  RequirementUserTxn RUT WITH (NOLOCK) 
					--								   INNER JOIN UserMaster UM WITH (NOLOCK) ON RUT.TeamLead = um.UserID	
					--							    WHERE RUT.RequirementID = @RequirementId)
				     IF @ToEmailList <> '' and @ToEmailList IS NOT NULL
					   BEGIN
						  EXEC [dbo].[Usp_RTN_SendMail] @EmailTo = @ToEmailList, @EmailTemplateID = 64, @RequirementID = @RequirementID, @CandidateID= @CandidateID
					   END
					SELECT *
					FROM DBO.UDF_GetSPStatusAndMessage(1, 209);
                 END;

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     ROLLBACK TRANSACTION;
                 END;
             EXEC uspErrorHandling;
             SELECT *
             FROM DBO.UDF_GetSPStatusAndMessage(0, 208);
         END CATCH;
     END;

GO

