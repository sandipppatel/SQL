CREATE PROCEDURE [Beta_Usp_Career_IU_CandidateResumeInfo]
-- =============================================
-- Author:		Apeksha Patel
-- Create date: 14-March-2019
-- Description: Insert/update Candidate ResumeInfo
-- 	Parameters	:	

/*
EXEC	 [dbo].[Beta_Usp_Career_IU_CandidateResumeInfo]
		@CandidateID = 864546,
		@Prefix = NULL,
		@FirstName = N'test',
		@MiddleName = NULL,
		@LastName = NULL,
		@Birthdate = NULL,
		@Email = NULL,
		@VerifiedByEmail = NULL,
		@AdditionalInfo = NULL,
		@ProfileUpdatedOn = NULL,
		@Password = NULL,
		@Home = NULL,
		@Mobile = N'3333333333',
		@Work = NULL,
		@Extension = NULL,
		@Fax = NULL,
		@CreatedOrModifiedBy = 66,
		@CandidateMarriageStatusID = NULL,
		@MarriageStatusTypeID = NULL,
		@ResumeID = 844198,
		@ResumeLabel = N'test for new phone',
		@ResumeContent = N'"<p>test&nbsp;for new&nbsp;phone</p>"',
		@HTMLResumeContent = N'"<p>test&nbsp;for new&nbsp;phone</p>"',
		@CreatedDate=N'11/01/2015',
		@DisplayCandidateResumeID = 844203,
		@PortalID = NULL,
		@PortalName = NULL,
		@PortalResumeID = NULL,
		@FlagIDs = NULL,
		@Comment = NULL
*/

-- =============================================
-- Add the parameters for the stored procedure here		
@CandidateID            INT           = 0,
@Prefix                 VARCHAR(10)   = NULL,
@FirstName              VARCHAR(50)   = NULL,
@MiddleName             VARCHAR(30)   = NULL,
@LastName               VARCHAR(50)   = NULL,
@SSN                    VARCHAR(250)  = NULL,
@Birthdate              DATETIME      = NULL,
@Email                  VARCHAR(255)  = NULL,
@VerifiedByEmail        BIT           = 0,
@AdditionalInfo         VARCHAR(MAX)  = NULL,
@ProfileUpdatedOn       DATETIME      = NULL,
@Password               NVARCHAR(100) = NULL,
--CandidatePhone
@Home                   VARCHAR(15)   = NULL,
@Mobile                 VARCHAR(15)   = NULL,
@Work                   VARCHAR(15)   = NULL,
@Extension              VARCHAR(10)   = NULL,
@Fax                    VARCHAR(15)   = NULL,
@OtherPhone             VARCHAR(15)   = NULL,
@CreatedOrModifiedBy    INT           = 0,
--CandidateMarriageStatus
-- ,@CandidateMarriageStatusID int=0
--,@MarriageStatusTypeID INT = 0
--CandidateResume
--,@ResumeID int=0
@ResumeLabel            VARCHAR(100)  = NULL,
@HTMLResumeContent      VARCHAR(MAX)  = NULL,
@ResumeContent          VARCHAR(MAX)  = NULL,
@CreatedDate            DATETIME      = NULL,
--DisplayCandidateResume
-- ,@DisplayCandidateResumeID int=0
--CandidatePortal
-- ,@PortalID int=0
@PortalNameID           INT           = NULL,
@PortalResumeID         VARCHAR(50)   = NULL,
--CandidateFlag
@FlagIDs                VARCHAR(MAX)  = NULL,
@Comment                VARCHAR(MAX)  = NULL,
	
--CandidateAdress
@Address1               VARCHAR(200)  = NULL,
@Address2               VARCHAR(200)  = NULL,
@ZIPCode                NVARCHAR(15)  = NULL,
@ZIPCodeID              INT           = 0,
@AddressID              INT           = 0,
@IsRAR                  BIT           = 0,
@CompanyID              TINYINT       = 1,
@CountryId				 INT			= 0,
@CityID					 INT			= 0,
@CandidateRegistrationSourceMasterId INT = 0,
@CandidateJobLocationID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
		
             --add/update CandidateMaster

             EXEC dbo.Beta_Usp_Career_IU_CandidateMaster
                  @CandidateID,
                  @Prefix,
                  @FirstName,
                  @MiddleName,
                  @LastName,
                  @SSN,
                  @Birthdate,
                  @Email,
                  NULL,
                  @VerifiedByEmail,
                  @AdditionalInfo,
                  @ProfileUpdatedOn,
                  @Password,
                  @Home,
                  @Mobile,
                  @Work,
                  @Extension,
                  @Fax,
                  @OtherPhone,
                  @CreatedOrModifiedBy,
          @IsRAR,
                  @CompanyID,				  
                  @ID OUTPUT,
				  0,
					NULL,
					NULL,
					NULL,
					NULL,
				  @CountryId,
				  @CityID,
				  @CandidateRegistrationSourceMasterId,
				  @CandidateJobLocationID;
             SET @CandidateID = @ID;
             IF(@CandidateID <> 0)
                 BEGIN
                     SET @ID = 0;
                     EXEC dbo.Beta_Usp_Career_IU_AddressMaster
                          @Address1,
                          @Address2,
                          @ZIPCode,
                          @ZIPCodeID,
                          @AddressID,
                          @ID OUTPUT;
                     IF(@ID <> 0
                        AND @ID IS NOT NULL
                        AND NOT EXISTS
                       (
                           SELECT 1
                           FROM CandidateContactTxn WITH (NOLOCK)
                           WHERE CandidateID = @CandidateID
                       ))
                         BEGIN
                             INSERT INTO [dbo].[CandidateContactTxn]
                             ([AddressID],
                              [CandidateID]
                             )
                             VALUES
                             (@ID,
                              @CandidateID
                             );
                         END;
	

                     --------------------------START Added by Nehal T - 06/29/2017---------------------------------------
                     --IF PSI CANDIDATE AND ZIPCODE IS NULL/BLANK THEN 
                     --GET ADDRESSID FOR THAT CANDIDATE AND DELETE IT FROM CANDIDATE CONTACT TXN AND  ADDRESS MASTER AS WELL
                     --BECAUSE ZIP CODE IS NOT MANDATORY/EXEMPT FOR PSI CANDIDATE
                     IF @PortalNameID IS NOT NULL
                        AND @PortalNameID = 18
                        AND (@ZIPCODE IS NULL
                             OR @ZIPCODE = '')
                         BEGIN
                             IF @AddressID = 0
                                 BEGIN
                                     SET @AddressID =
                                     (
                                         SELECT TOP 1 AddressID
                                         FROM CandidateContactTxn WITH (NOLOCK)
                                         WHERE CandidateID = @CandidateID
                                     ); --WE DO  NOT NEED TOP 1 here but i found 1 same record in production so included top 1 in it
                                 END;
                             DELETE FROM CandidateContactTxn
                             WHERE CandidateID = @CandidateID
                                   AND AddressID = @AddressID;
                             DELETE FROM AddressMaster
                             WHERE AddressID = @AddressID;
                         END;
                     ----------------------------END Added by Nehal T - 06/29/2017---------------------------------------


                     IF EXISTS
                     (
                         SELECT 1
                         FROM CandidateFlag WITH (nolock)
                         WHERE CandidateID = @CandidateID
                               AND FlagID IN(8, 11, 14) --8-not rehirable , 11 - unsubscribe , 14 - DNC
                     )
                         BEGIN
                             SELECT @ResumeContent = ResumeContent
                             FROM CandidateResume WITH (nolock)
                             WHERE CandidateID = @CandidateID;
                             SELECT @HTMLResumeContent = HTMLResumeContent
                             FROM DisplayCandidateResume WITH (nolock)
                             WHERE CandidateID = @CandidateID;
                         END;
                     --add/update/del CandidateFlag
                     EXEC @ID = dbo.Beta_Usp_Career_Candidate_Flags
                          @CandidateID,
                       @FlagIDs,
                          @Comment,
                          @CreatedOrModifiedBy;
                 END;

             --ADD/UPDATE/DEL CANDIDATEPORTAL
             IF NOT EXISTS
             (
                 SELECT 1
                 FROM CandidatePortal WITH (NOLOCK)
                 WHERE CandidateID = @CandidateID
             )
                 BEGIN
                     IF(@PortalNameID IS NOT NULL
                        AND @PortalNameID <> 0)
                     --INSERT
                         BEGIN
                             INSERT INTO [DBO].[CandidatePortal]
                             (PortalNameID,
                              PORTALRESUMEID,
                              CANDIDATEID,
                              CreatedBy
                             )
                             VALUES
                             (@PortalNameID,
                              @PORTALRESUMEID,
                              @CANDIDATEID,
                              @CreatedOrModifiedBy
                             );
                         END;
                 END;
             --update
             -- Comment By Shailesh Desai On 18 March 2020
             --ELSE
             --BEGIN
             --	IF (
             --	@PortalNameID IS NOT NULL
             --		AND	@PortalNameID != 0
             --			)
             --	BEGIN
             --		UPDATE [DBO].[CandidatePortal]
             --		SET PortalNameID = @PortalNameID
             --			,PORTALRESUMEID = @PORTALRESUMEID
             --		WHERE CandidateID = @CandidateID
             --	END
             --	ELSE
             --	BEGIN
             --		DELETE [DBO].[CandidatePortal]
             --		WHERE CandidateID = @CandidateID
             --	END
             --END
             --add/update CandidateResume
             IF NOT EXISTS
             (
                 SELECT 1
                 FROM CandidateResume WITH (NOLOCK)
                 WHERE CandidateID = @CandidateID
             )
                 BEGIN
                     --insert
                     INSERT INTO [dbo].CandidateResume
                     (ResumeLabel,
                      ResumeContent,
                      CreatedDate,
                      CandidateID
                     )
                     VALUES
                     (RTRIM(LTRIM(@ResumeLabel)),
                      @ResumeContent,
                      @CreatedDate,
                      @CandidateID
                     );
                 END;
                     --UPDATE

             ELSE
                 BEGIN
                     UPDATE [dbo].CandidateResume
                       SET
                           ResumeLabel = RTRIM(LTRIM(@ResumeLabel)),
                           ResumeContent = @ResumeContent,
                           CreatedDate = @CreatedDate
                     WHERE CandidateID = @CandidateID;
                 END;

             --add/update dispaly CandidateResume
             IF NOT EXISTS
             (
                 SELECT 1
                 FROM DisplayCandidateResume WITH (NOLOCK)
                 WHERE CandidateID = @CandidateID
             )
                 BEGIN
                     --insert
                     INSERT INTO [dbo].DisplayCandidateResume
                     (HTMLResumeContent,
                      CandidateID
                     )
                     VALUES
                     (@HTMLResumeContent,
                      @CandidateID
                     );
                 END;
                     --UPDATE

             ELSE
                 BEGIN
                     UPDATE [dbo].DisplayCandidateResume
                       SET
                           HTMLResumeContent = @HTMLResumeContent
                     WHERE CandidateID = @CandidateID;
                 END;
             SELECT @CandidateID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

