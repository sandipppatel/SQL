
CREATE PROCEDURE [dbo].[usp_AI_IU_CandidateMaster] 
-- ============================================= 
-- Author		: Nikita 
-- Create date	: 28-10-2015  
-- Update date	: 26-11-2015 
-- Description	: Insert/update Candidate master 
--updated database Check candidate email,mobile and home 
/* Parameters	: 
Declare ID int  
EXEC	 [dbo].[usp_AI_IU_CandidateMaster] 
		@CandidateID = 1, 
		@Prefix = NULL, 
		@FirstName = N'RANJANA', 
		@MiddleName = NULL, 
		@LastName = N'PAUL', 
		@SSN = NULL, 
		@Birthdate = NULL, 
		@Email = N'ranjan3paul@yahoo.com', 
		@Relocation = NULL, 
		@VerifiedByEmail = NULL, 
		@AdditionalInfo = N'Industry	CompanySize:	NoPreference', 
		@ProfileUpdatedOn = NULL, 
		@Password = N'VS3IP8UHpKJxz0Yw4fVfAw==', 
		@Home = N'9999999999', 
		@Mobile = N'9999999999', 
		@Work = N'9999999999', 
		@Extension = N'1234', 
		@Fax = N'9999999999', 
		@CreatedOrModifiedBy= 66, 
		@ID = @ID OUTPUT 
 
---------------------------------------------------------------------------------------------------- 
Update History :- 
---------------------------------------------------------------------------------------------------- 
SrNo.                        UpdatedDate                    UpdatedBy                     Description 
1.							 11 May 2022					Brijesh						  UPDATED COUNTRYID IN CANDIDATEMASTER For CAB 7843 
2.							 18 Aug 2022					Brajesh						  UPDATED CityID IN CANDIDATEMASTER For CAB 8289 
3.							 08 Sept 2022				    Vaibhavi Rawal				  update SSN on [HiringBackgroundAndDrugCheck] CAB 8369 
4.							 27 Feb 2023					Vaibhavi Rawal				  Change password to password hash for security : feedback by Pfizer 
5.						     14 Apr 2023					Vaibhavi Rawal				  fix for new encryption for Pfizer 
6.							 30 June 2023					Kunal Adhikari			      Added code to insert data in table CandidateInfoTracetxn 
7.							 21 Aug 2022					Kunal						  Added Code of EXEC dbo.[Usp_IU_CandidateInfoTraceTxn] 
8.							 14 Sept 2023					Kunal						  Added code of EXEC [Usp_IU_CandidateReferralLog]  --Brajesh/Vaibhavi 
9.							 24 Nov 2023					Anugrah						  Added ISNULL() condition on UPDATE query to prevent overwriting of existing data 
10.							 22 March 2024				    Kunal						  Added code to create candidate on SourcePros Or SourceAbled too	
11.                          28 MAY 2025             	    Kushal K P                    Added CompanyID check before IU 
*/ 
-- ============================================= 
-- Add the parameters for the stored procedure here		 
@CandidateID         INT           = 0, 
@Prefix              VARCHAR(10)   = NULL, 
@FirstName           VARCHAR(50)   = NULL, 
@MiddleName          VARCHAR(30)   = NULL, 
@LastName            VARCHAR(50)   = NULL, 
@SSN                 VARCHAR(250)  = NULL, 
@Birthdate           DATETIME      = NULL, 
@Email               VARCHAR(255)  = NULL, 
@Relocation          BIT           = 0, 
@VerifiedByEmail     BIT           = 0, 
@AdditionalInfo      VARCHAR(MAX)  = NULL, 
@ProfileUpdatedOn    DATETIME      = NULL, 
@Password            NVARCHAR(100) = NULL, 
@Home                VARCHAR(15)   = NULL, 
@Mobile              VARCHAR(15)   = NULL, 
@Work                VARCHAR(15)   = NULL, 
@Extension           VARCHAR(10)   = NULL, 
@Fax                 VARCHAR(15)   = NULL, 
@OtherPhone          VARCHAR(15)   = NULL, 
@CreatedOrModifiedBy INT           = 0, 
@IsRAR               BIT           = 0, 
@CompanyID           INT           = 0, --Added by Drashti on 29th May 2017 
@JobCoach            INT           = 0, 
@EmployeeSID         VARCHAR(100)  = NULL, --Added by Vaibhavi on 13 Jan 2021 for timesheet : requested by gerald 
@WorkExperienceTypeId INT = 0, 
--Start: Added by Suchit - AS it is used in Client Portal. Do not comment it. 
@ReferralFullName nvarchar(128) = NULL, 
@ReferralEmail nvarchar(128) = NULL, 
@TenantMasterId INT = NULL, 
@CandidateSourceMasterID INT = NULL, 
@ClientID INT = NULL, 
@CandidateSourceTxnID INT = NULL, 
@OtherClientJobRestrictTime DATETIME = NULL, 
@CountryID INT = 0, 
@CityID INT = 0, 
--End: 
@PasswordHashEncoded 	NVARCHAR(2048) = NULL, 
@Salt						NVARCHAR(32) = NULL, 
--@NewSSN					VARCHAR(255) = NULL, 
@ID                  INT OUTPUT 
AS 
    BEGIN 
        BEGIN TRY 
            ---SET NOCOUNT ON added to prevent extra result sets from 
            SET NOCOUNT ON; 
			DECLARE @SourceComment VARCHAR(100) 
			SET @SOurceComment ='usp_AI_IU_CandidateMaster' 
 
            -- only check if @CandidateID is not provided (CAB 7855) 
            IF @CandidateID = 0 OR @CandidateID IS NULL 
                BEGIN 
                    --check if candidate with same email or mobile or phone exist. 
                    SELECT @CandidateID = CandidateID 
                    FROM CandidateMaster cand WITH (NOLOCK) 
                    WHERE  
                    ( 
                        Email = CASE WHEN @Email <> '' AND @Email IS NOT NULL THEN @Email END 
                            OR Mobile = CASE WHEN @Mobile <> '' AND @Mobile IS NOT NULL THEN @Mobile END 
                            OR Mobile = CASE WHEN @Home <> '' AND @Home IS NOT NULL THEN @Home END 
                            OR Home = CASE WHEN @Home <> '' AND @Home IS NOT NULL THEN @Home END 
                            OR Home = CASE WHEN @Mobile <> '' AND @Mobile IS NOT NULL THEN @Mobile END 
                    ) 
                        AND CandidateID <> @CandidateID
                        and companyID = @CompanyID;

                    
                END 
            -- end CAB 7855 
 
 
 
            DECLARE @FL CHAR(1), @LL CHAR(1), @Code VARCHAR(100); 
            DECLARE @L INT= 0; 
            IF @FirstName IS NOT NULL AND @FirstName <> '' 
                BEGIN 
                    SET @FL = UPPER((SELECT SUBSTRING(RTRIM(LTRIM(@FirstName)), 0, 2))); 
                END; 
            IF @LastName IS NOT NULL AND @LastName <> '' 
                BEGIN 
                    SET @LL = UPPER((SELECT SUBSTRING(RTRIM(LTRIM(@LastName)), 0, 2))); 
                END; 
             
            DECLARE @IsSACompany BIT = 0; 
            IF EXISTS (SELECT 1 FROM UserMaster WITH (NOLOCK) WHERE UserID = @CreatedOrModifiedBy AND CompanyID = 1) 
                BEGIN 
                    SET @IsSACompany = 1; 
                END; 
            ELSE 
                BEGIN 
                    SET @IsSACompany = 0; 
                END; 
					 
			IF @CountryID =0 OR @CountryID IS NULL 
                BEGIN 
                    SET @CountryID = 1; 
             END; 
 
 
            IF (@CandidateID = 0 OR @CandidateID IS NULL) 
                AND NOT EXISTS (SELECT 1 FROM CandidateMaster WITH (NOLOCK) WHERE Email = @Email and CompanyID =@CompanyID) 
                BEGIN ----------  Insert record 
                    INSERT INTO [dbo].[CandidateMaster] 
                    ( 
                        Prefix, 
                        FirstName, 
                        MiddleName, 
                        LastName, 
                        SSN, 
                        Birthdate, 
                        Email, 
                        Relocation, 
                        VerifiedByEmail, 
                        AdditionalInfo, 
                        ProfileUpdatedOn, 
                        [Password], 
                        Fax, 
                        Mobile, 
                        Home, 
                        WORK, 
                        WorkExt, 
                        CreatedBy, 
                        CreatedDate, 
                        ModifiedBy, 
                        ModifiedDate, 
                        IsRAR, 
                        CompanyID, --Added by Drashti on 29th May 2017 
                        AssignedJobCoach, -- Added by Vaibhavi on 26th Jan 2020 for assigning job coach to candidate when created 
                        EmployeeSID, --Added by Vaibhavi on 13 Jan 2021 for timesheet : requested by gerald, 
                        WorkExperienceTypeId,  
                        TenantMasterId, 
                        CandidateSourceMasterID, 
                        ClientID, 
                        CandidateSourceTxnID, 
                        OtherClientJobRestrictTime, 
						CountryID, 
						CityID, 
						PasswordHashEncoded, 
						Salt 
						--NewSSN 
                    ) 
                    VALUES 
                    ( 
                        @Prefix, 
                        RTRIM(LTRIM(@FirstName)), 
                        RTRIM(LTRIM(@MiddleName)), 
                        RTRIM(LTRIM(@LastName)), 
                        RTRIM(LTRIM(@SSN)), 
                        @Birthdate, 
                        RTRIM(LTRIM(LOWER(@Email))), 
                        @Relocation, 
                        @VerifiedByEmail, 
                        @AdditionalInfo, 
                        GETDATE(), --@ProfileUpdatedOn--commented by Nehal T - 04/04/2017 
                        @Password, 
                        @Fax, 
                        REPLACE(@Mobile, '-', ''), 
                        REPLACE(@Home, '-', ''), 
                        REPLACE(@Work, '-', ''), 
                        @Extension, 
                        @CreatedOrModifiedBy, 
                        GETDATE(), 
                        @CreatedOrModifiedBy, 
                        GETDATE(), 
                        @IsRAR, 
                        @CompanyID, --Added by Drashti on 29th May 2017 
                        @JobCoach, -- Added by Vaibhavi on 26th Jan 2020 for assigning job coach to candidate when created 
                        @EmployeeSID, --Added by Vaibhavi on 13 Jan 2021 for timesheet : requested by gerald 
                        @WorkExperienceTypeId,  
                        @TenantMasterId, 
                        @CandidateSourceMasterID, 
                        @ClientID, 
                        @CandidateSourceTxnID, 
                        @OtherClientJobRestrictTime, 
						@CountryID, 
						@CityID, 
						@PasswordHashEncoded, 
						CASE WHEN @Salt IS NOT NULL THEN CONVERT(VARBINARY(32), @Salt) 
								ELSE CONVERT(VARBINARY(32), N'') END 
                    ); 
                    SET @ID = IDENT_CURRENT('CandidateMaster'); 
 
                    --IU Referral INFO 
                    IF(@ReferralEmail != '' AND @ReferralEmail IS NOT NULL 
                        AND @ReferralFullName != '' AND @ReferralFullName IS NOT NULL) 
                        BEGIN 
                            EXEC dbo.Usp_SC_IU_CandidateReferral 
                                    @CandidateID = @ID, 
                                    @ReferredName = @ReferralFullName, 
                                    @ReferredEmail = @ReferralEmail, 
                                    @ClientID = @ClientID; 
                        END; 
 
						--INSERT INTO CandidateInfoTracetxn(Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,CreatedBy,CreatedDate,SourceComment,OtherCandidateSource) 
						--SELECT top 1 Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,CreatedBy,CreatedDate,'usp_IU_CandidateMaster',OtherCandidateSource  
						--FROM CandidateMaster WITH(NOLOCK) ORDER by 1 DESC  
						EXEC dbo.[Usp_IU_CandidateInfoTraceTxn] @Candidateid=0,@SourceComment=@SourceComment,@Userid=@CreatedOrModifiedBy	 
 
						 
						                END; 
            ELSE 
                BEGIN ----------- Update record 
                    UPDATE [dbo].[CandidateMaster] 
                    SET 
                        Prefix = ISNULL(Prefix, RTRIM(LTRIM(@Prefix))), 
                        FirstName = ISNULL(FirstName, RTRIM(LTRIM(@FirstName))), 
                        MiddleName = ISNULL(MiddleName, RTRIM(LTRIM(@MiddleName))), 
                        LastName = ISNULL(LastName, RTRIM(LTRIM(@LastName))), 
                        SSN = ISNULL(SSN, RTRIM(LTRIM(@SSN))), 
                        Birthdate = ISNULL(Birthdate, @Birthdate), 
                        Email = ISNULL(Email, RTRIM(LTRIM(LOWER(@Email)))), 
                        VerifiedByEmail = ISNULL(VerifiedByEmail, @VerifiedByEmail), 
                        ProfileUpdatedOn = ISNULL(ProfileUpdatedOn, GETDATE()), --@ProfileUpdatedOn--commented by Nehal T - 04/04/2017 
                        Home = ISNULL(Home, REPLACE(@Home, '-', '')), 
                        Mobile = ISNULL(Mobile, REPLACE(@Mobile, '-', '')), 
                        WORK = ISNULL(WORK, REPLACE(@Work, '-', '')), 
                        WorkExt = ISNULL(WorkExt, @Extension), 
                        Fax = ISNULL(Fax, @Fax), 
                        ModifiedBy = ISNULL(ModifiedBy, @CreatedOrModifiedBy), 
                        ModifiedDate = ISNULL(ModifiedDate, GETDATE()), 
                        IsRAR = ISNULL(IsRAR, @IsRAR), 
                        CompanyID = ISNULL(CompanyID, @CompanyID), 
                        AssignedJobCoach = ISNULL(AssignedJobCoach, @JobCoach), -- Added by Vaibhavi on 26th Jan 2020 for assigning job coach to candidate when created 
                        EmployeeSID = ISNULL(EmployeeSID,@EmployeeSID), --Added by Vaibhavi on 13 Jan 2021 for timesheet : requested by gerald 
                        WorkExperienceTypeId = ISNULL(WorkExperienceTypeId,@WorkExperienceTypeId ), 
                        CandidateSourceMasterID=  ISNULL(CandidateSourceMasterID, @CandidateSourceMasterID), 
                        ClientID= ISNULL(ClientID, @ClientID), 
                        CandidateSourceTxnID = ISNULL(CandidateSourceTxnID, @CandidateSourceTxnID), 
                        OtherClientJobRestrictTime= ISNULL(OtherClientJobRestrictTime,@OtherClientJobRestrictTime), 
						CountryID=ISNULL(CountryID, @CountryID), 
						CityID=ISNULL(CityID, @CityID) 
                    WHERE CandidateID = @CandidateID; 
 
					--INSERT INTO CandidateInfoTracetxn(Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,ModifiedBy,ModifiedDate,sourcecomment,OtherCandidateSource) 
					--SELECT top 1 Candidateid,@ClientID,@CandidateSourceMasterID,@CandidateSourceTxnID,@CompanyID,@JobCoach,@CreatedOrModifiedBy,GETDATE(),'usp_IU_CandidateMaster',OtherCandidateSource  
					--FROM Candidatemaster WITH(NOLOCK) 
					--WHERE CandidateID = @CandidateID;   
					EXEC dbo.[Usp_IU_CandidateInfoTraceTxn] @Candidateid=@Candidateid,@SourceComment=@SourceComment,@Userid=@CreatedOrModifiedBy 
					 
					 
                    IF (@Password IS NOT NULL AND @Password <> '') OR (@PasswordHashEncoded IS NOT NULL AND @PasswordHashEncoded <> '') 
                        BEGIN 
                            UPDATE [dbo].[CandidateMaster] 
                            SET [Password] = @Password, 
								PasswordHashEncoded = @PasswordHashEncoded, 
								Salt = CASE WHEN @Salt IS NOT NULL THEN CONVERT(VARBINARY(32), @Salt) 
								ELSE CONVERT(VARBINARY(32), N'') END 
                            WHERE CandidateID = @CandidateID; 
 
					--INSERT INTO CandidateInfoTracetxn(Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,ModifiedBy,ModifiedDate,sourcecomment,OtherCandidateSource) 
					--SELECT top 1 Candidateid,@ClientID,@CandidateSourceMasterID,@CandidateSourceTxnID,@CompanyID,@JobCoach,@CreatedOrModifiedBy,GETDATE(),'usp_IU_CandidateMaster',OtherCandidateSource  
					--FROM Candidatemaster WITH(NOLOCK) 
					--WHERE CandidateID = @CandidateID; 
					EXEC dbo.[Usp_IU_CandidateInfoTraceTxn] @Candidateid=@Candidateid,@SourceComment=@SourceComment,@Userid=@CreatedOrModifiedBy 
                        END; 
                    SET @ID = @CandidateID; 
 
					IF RTRIM(LTRIM(@SSN)) IS NOT NULL AND RTRIM(LTRIM(@SSN)) <> '' 
					BEGIN 
					-- added by vaibhavi raval on 8 Sept 2022 - update SSN on [HiringBackgroundAndDrugCheck] 
					DECLARE @BGDCID INT = 0 
					SELECT @BGDCID = BackgroundAndDrugCheckID 
                             FROM HiringBackgroundAndDrugCheck BC WITH (NOLOCK)  
					INNER JOIN OfferAcceptedTxn OAT WITH(NOLOCK) ON OAT.OfferAcceptedID = BC.OfferAcceptedID 
					INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID 
					INNER JOIN MultipleSelection MS WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID 
					INNER JOIN Selection S WITH(NOLOCK) ON MS.SelectionID = S.SelectionID										 
					WHERE S.CandidateID = @ID 
 
					UPDATE [dbo].[HiringBackgroundAndDrugCheck]  
					SET ApplicableSSN = RTRIM(LTRIM(@SSN)) 
					--NewApplicableSSN = RTRIM(LTRIM(@NewSSN))  
					WHERE BackgroundAndDrugCheckID = @BGDCID 
					-- end added by vaibhavi raval on 8 Sept 2022 - update SSN on [HiringBackgroundAndDrugCheck] 
					END 
                END; 
              
			 DECLARE @id_temp INT 
						IF @Countryid<>2 
						BEGIN 
						EXEC TalentArbor.DBO.usp_IU_CandidateMaster_SP @Prefix=@Prefix,@FirstName=@FirstName,@MiddleName=@MiddleName,@LastName=@LastName,@SSN=@SSN 
						,@Birthdate=@Birthdate,@Email=@Email,@Relocation=@Relocation,@VerifiedByEmail=@VerifiedByEmail 
						,@AdditionalInfo=@AdditionalInfo,@ProfileUpdatedOn=@ProfileUpdatedOn,@Password=@Password 
						,@Home=@Home,@Mobile=@Mobile,@Work=@Work,@Extension=@Extension,@Fax=@Fax,@OtherPhone=@OtherPhone 
						,@CreatedOrModifiedBy=@CreatedOrModifiedBy,@IsRAR=@IsRAR,@CountryID=@CountryID,@ID=@id_temp 
						END 
            SET @L = CASE WHEN @ID <> 0 THEN (SELECT LEN(@ID)) ELSE 0 END; 
            IF @ID <> 0 
                BEGIN 
                    SET @Code = 
                    ( 
                        SELECT(@FL + SUBSTRING(CONVERT( VARCHAR(255), NEWID()), 0, (8-@L)) + @LL) + CAST(@ID AS VARCHAR) 
                    ); 
                END; 
            ELSE 
                BEGIN 
                    SET @Code = 
                    ( 
                        SELECT(@FL + SUBSTRING(CONVERT( VARCHAR(255), NEWID()), 0, (8-@L)) + @LL) + CAST(@ID AS VARCHAR) 
                    ); 
                END; 
            IF EXISTS (SELECT 1 FROM CandidateMaster WITH (NOLOCK) WHERE CandidateCode = @Code) 
                BEGIN 
                    SET @Code = 
                    ( 
                        SELECT(@FL + SUBSTRING(CONVERT( VARCHAR(255), NEWID()), 0, (8-@L)) + @LL) + CAST(@ID AS VARCHAR) 
                    ); 
                END; 
            IF (SELECT CandidateCode FROM CandidateMaster WITH (NOLOCK) WHERE CandidateID = @ID) IS NULL 
                OR (SELECT CandidateCode FROM CandidateMaster WITH (NOLOCK) WHERE CandidateID = @ID) = '' 
                BEGIN 
                    UPDATE [dbo].[CandidateMaster] 
                    SET CandidateCode = @Code 
                    WHERE CandidateID = @ID; 
 
 
                END; 
            IF @JobCoach > 0 
                AND NOT EXISTS (SELECT 1 FROM CandidateAssignTxn WITH (NOLOCK) WHERE CandidateID = @ID AND UserID = @JobCoach) 
                AND @IsSACompany = 1 
                BEGIN 
                    INSERT INTO CandidateAssignTxn 
                    ( 
                        CandidateID, 
                        UserID, 
                        CandidateAssignDate, 
                        IsCandidateAssignActive, 
                        CreatedBy, 
                        CreatedDate, 
                        CompanyID 
                    ) 
                    VALUES 
                    ( 
                        @ID, 
                        @JobCoach, 
                        GETDATE(), 
                        1, 
                        @CreatedOrModifiedBy, 
                        GETDATE(), 
                        (SELECT CompanyID FROM CandidateMaster WITH (NOLOCK) WHERE CandidateID = @ID) 
                    ); 
                END; 
            SELECT @ID; 
        END TRY 
        BEGIN CATCH 
            EXEC dbo.uspErrorHandling; 
        END CATCH; 
    END;

GO

