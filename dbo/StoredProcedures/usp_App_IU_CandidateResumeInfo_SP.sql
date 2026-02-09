CREATE PROCEDURE [usp_App_IU_CandidateResumeInfo_SP]
/*
-- =============================================
    Author:		Sandip Patel
    Create date: 10-06-2019
    Description: Insert/update Candidate ResumeInfo
    Parameters	:	

EXEC	 [dbo].[usp_IU_CandidateResumeInfo]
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
	DECLARE 

-- =============================================
	-- Add the parameters for the stored procedure here	
	-- Revised - Kunal - 01/03/2023 - Added input parameter @PasswordhashEncoded,@Salt and related code --toseef	
    -- Revised - Toseef - 26/05/2023 - Added input parameter @country and CityID - CAB:5288
	-- Revised :by Kunal Adhikari On 14 July 2023- Added code to insert data in table CandidateInfoTracetxn
*/
	  @CandidateID INT = 0
	,@Prefix VARCHAR(10) = NULL
	,@FirstName VARCHAR(50) = NULL
	,@MiddleName VARCHAR(30) = NULL
	,@LastName VARCHAR(50) = NULL
	,@SSN VARCHAR(250) = NULL
	,@Birthdate DATETIME = NULL
	,@Email VARCHAR(255) = NULL
	,@VerifiedByEmail BIT = 0
	,@AdditionalInfo VARCHAR(max) = NULL
	,@ProfileUpdatedOn DATETIME = NULL
	,@Pwd NVARCHAR(100) = NULL

	--CandidatePhone
	,@Home VARCHAR(15) = NULL
	,@Mobile VARCHAR(15) = ''
	,@Work VARCHAR(15) = NULL
	,@Extension VARCHAR(10) = NULL
	,@Fax VARCHAR(15) = NULL
	,@OtherPhone VARCHAR(15) = NULL
	,@CreatedOrModifiedBy INT = 0

	--CandidateMarriageStatus
	,@MarriageStatusTypeID INT = 0

	--CandidateResume
	,@ResumeLabel VARCHAR(100) = ''
	,@HTMLResumeContent VARCHAR(max) = NULL
	,@ResumeContent VARCHAR(max) = ''
	,@CreatedDate DATETIME = NULL
	
	--CandidatePortal
	,@PortalNameID INT=NULL
	,@PortalResumeID VARCHAR(50) = NULL
	
	--CandidateFlag
	,@FlagIDs VARCHAR(max) = NULL
	,@Comment VARCHAR(MAX) = NULL
	
	--CandidateAdress
	,@Address1 VARCHAR(200) = NULL
	,@Address2 VARCHAR(200) = NULL
	,@ZIPCode NVARCHAR(15) = NULL
	,@AddressID INT = 0
	,@IsRAR BIT = 0
	,@CompanyID INT = 1  
	,@CategoryId varchar(50) = NULL
	,@CandidateCategoryMasterID INT = 0
	,@JobCoach INT = 0
    ,@CountryID INT = 1
	,@PasswordHashEncoded NVARCHAR(2048)=NULL
	,@Salt NVARCHAR(2048)=NULL
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		DECLARE @ID INT = 0, @CityID INT = 0,@ZIPCodeID INT
		SET @ZIPCodeID=(SELECT top 1 zipcodeid from zipcodemaster WITH(NOLOCK) WHERE zipcode=@ZIPCode)

		DECLARE @portalName VARCHAR(255),@CreatedOrModifiedName VARCHAR(25)

		SELECT @PortalNameid = PortalNameid,@portalName=PortalNameText FROM PortalNameMaster WITH(NOLOCK)
		WHERE PortalNameText='SourceAbled ATS'

		SELECT TOP 1 @CreatedOrModifiedName = UserEmail FROM SourceAbled.DBO.UserMaster WITH(NOLOCK) WHERE Userid=@CreatedOrModifiedBy

		SELECT TOP 1 @CreatedOrModifiedBy = Userid FROM UserMaster WITH(NOLOCK) WHERE UserEmail = @CreatedOrModifiedName

		 IF @CreatedOrModifiedBy = 0 OR @CreatedOrModifiedBy = ''
		 BEGIN
		   SET @CreatedOrModifiedBy=1
		 END




		--IF @Pwd IS NOT NULL AND @Pwd <> ''
		--BEGIN
		--         SET @Pwd = dbo.udf_EncryDecry(@Pwd, 1);
		--END;
		
		IF (@JobCoach = 0 OR @JobCoach IS NULL)
		BEGIN
			SET @JobCoach = @CreatedOrModifiedBy
		END;

        DECLARE @IsNewCandidate BIT = 0
        IF (@CandidateID <> 0)
		BEGIN
            SET @IsNewCandidate = 1
        END

        DECLARE
            @CandidateSourceMasterID    INT = 6,
            @CandidateSourceTxnID	    INT = 3,
            @ReferrerName	            VARCHAR(100) = 'Support Provider'
                        
        If @CityID = 0
        BEGIN 
		SET @CityID= (SELECT TOP 1 CITYM.CityID
                            FROM  dbo.ZIPCodeMaster AS ZM WITH(NOLOCK)
                            LEFT OUTER JOIN dbo.CityMaster AS CITYM WITH(NOLOCK) ON CITYM.CityID = ZM.CityID
                            where ZM.ZIPCode= @ZIPCode)
        END 

		IF @CountryID IS NULL OR @CountryID='' OR @CountryID=0
		BEGIN
			SET @CountryID = 1
		END

		SELECT @CandidateID=candidateid from CandidateMaster WITH(NOLOCK)
		WHERE Email = @Email

		--ADD/UPDATE CANDIDATEMASTER
        DECLARE @VSalt VARBINARY(32) = NULL;
		SET @VSalt= CONVERT(varbinary(32), CONVERT(nvarchar(2048),@Salt));
       
	   IF NOT EXISTS(SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Email=@Email OR Mobile=@Mobile) 
					AND(
					@CandidateID = 0
					OR @CandidateID IS NULL
					)
			BEGIN ----------  Insert record
				INSERT INTO [dbo].[CandidateMaster] (
					Prefix
					,FirstName
					,MiddleName
					,LastName
					,SSN
					,Birthdate
					,Email
					,Relocation
					,VerifiedByEmail
					,AdditionalInfo
					,ProfileUpdatedOn
					,Password
					,Fax					
					,Mobile
					,Home
					,WORK
					,WorkExt
					,CreatedBy
					,CreatedDate
					,ModifiedBy
					,ModifiedDate
					,IsRAR 
					,CountryID
					)
				VALUES (
					@Prefix
					,RTRIM(LTRIM(@FirstName))
					,RTRIM(LTRIM(@MiddleName))
					,RTRIM(LTRIM(@LastName))
					,RTRIM(LTRIM(@SSN))
					,@Birthdate
					,RTRIM(LTRIM(LOWER(@Email)))
					,NULL
					,@VerifiedByEmail
					,@AdditionalInfo
					,GETDATE()--@ProfileUpdatedOn--commented by Nehal T - 04/04/2017
					,@Pwd
					,@Fax					
					,@Mobile
					,@Home
					,@Work
					,@Extension
					,@CreatedOrModifiedBy
					,GETDATE()
					,@CreatedOrModifiedBy
					,GETDATE()
					,@IsRAR
					,@CountryID
					)

			SET @ID = IDENT_CURRENT('CandidateMaster')
			END
		--	ELSE
		--	BEGIN ----------- Update record
		--	SET @CandidateID=(SELECT Candidateid FROM CandidateMaster WITH(NOLOCK)WHERE Email=@Email)
		--		UPDATE [dbo].[CandidateMaster]
		--		SET Prefix = RTRIM(LTRIM(@Prefix))
		--			,FirstName = RTRIM(LTRIM(@FirstName))
		--			,MiddleName = RTRIM(LTRIM(@MiddleName))
		--			,LastName = RTRIM(LTRIM(@LastName))
		--			,SSN = RTRIM(LTRIM(@SSN))
		--			,Birthdate = @Birthdate
		--			,Email = RTRIM(LTRIM(LOWER(@Email)))
		--			,VerifiedByEmail = @VerifiedByEmail
		--			,ProfileUpdatedOn = GETDATE()--@ProfileUpdatedOn--commented by Nehal T - 04/04/2017
		--			,Home = @Home
		--			,Mobile = @Mobile
		--			,WORK = @Work
		--			,WorkExt = @Extension
		--			,Fax = @Fax					
		--			,ModifiedBy = @CreatedOrModifiedBy
		--			,ModifiedDate = GETDATE()
		--			,IsRAR = @IsRAR
		--			,CountryID = @CountryID
		--		WHERE CandidateID = @CandidateID
		--		SET @ID=@CandidateID
		--END

       SET @Candidateid=@ID

--SELECT @Candidateid

        -- START: Added by Sudhir 29 Sep 2021
        IF @IsNewCandidate = 0
        BEGIN
                        
            --IF (@CompanyID > 1 AND @CompanyID <> 1)
            --BEGIN
            --    SELECT @ReferrerName = (CM.CompanyName + ' (Support Provider)'),
            --            @CandidateSourceTxnID = (CASE 
            --                WHEN CM.CompanyTypeID = 1 -- Company
            --                    THEN 3
            --                WHEN CM.CompanyTypeID = 2 -- University
            --                    THEN 4
            --                ELSE 7 -- Other
            --            END)
            --        FROM CompanyMaster CM WITH(NOLOCK) WHERE CM.CompanyID = @CompanyID
            --END

            UPDATE [dbo].[CandidateMaster] 
            SET
                CandidateSourceMasterID = @CandidateSourceMasterID,
                CandidateSourceTxnID = @CandidateSourceTxnID
                --ReferralFullName = @ReferrerName               
            WHERE CandidateID = @CandidateID

			--INSERT INTO CandidateInfoTracetxn(Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,ModifiedBy,ModifiedDate,SourceComment)
			--SELECT top 1 Candidateid,ClientID,CandidateSourceMasterid,candidatesourcetxnid,CompanyID,AssignedJobCoach,ModifiedBy,GETDATE(),'usp_App_IU_CandidateResumeInfo' 
			--FROM Candidatemaster WITH(NOLOCK)
			--WHERE CandidateID = @CandidateID;  
        END
        -- END: Added by Sudhir 29 Sep 2021

		IF (@CandidateID <> 0)
		BEGIN            
			-- ADD/UPDATE/DEL CandidateMarriageStatus
			IF NOT EXISTS (
					SELECT 1
					FROM [CandidateMarriageStatus] WITH (NOLOCK)
					WHERE CandidateID = @CandidateID
					)
			BEGIN
				IF (@MARRIAGESTATUSTYPEID <> 0)
					--INSERT
				BEGIN
					INSERT INTO [DBO].[CandidateMarriageStatus] (
						MARRIAGESTATUSTYPEID
						,CANDIDATEID
						)
					VALUES (
						@MARRIAGESTATUSTYPEID
						,@CANDIDATEID
						)
				END
			END--UPDATE
			ELSE
			BEGIN
				IF (@MARRIAGESTATUSTYPEID <> 0)
				BEGIN
					UPDATE [DBO].[CANDIDATEMARRIAGESTATUS]
					SET MARRIAGESTATUSTYPEID = @MARRIAGESTATUSTYPEID
					WHERE CANDIDATEID = @CANDIDATEID --and CANDIDATEMARRIAGESTATUSID=@CANDIDATEMARRIAGESTATUSID	
				END
				ELSE
				BEGIN
					DELETE [DBO].[CANDIDATEMARRIAGESTATUS]
					WHERE CANDIDATEID = @CANDIDATEID ---CANDIDATEMARRIAGESTATUSID=@CANDIDATEMARRIAGESTATUSID	
				END
						--SET  @ID=@CANDIDATEMARRIAGESTATUSID
			END
			
			--SET @ID = 0
            --IF @AddressID = 0 OR @AddressID IS NULL
            --    BEGIN
            --        SELECT top 1 @AddressID = AddressID
            --        FROM CandidateContactTxn WITH (NOLOCK)
            --        WHERE CandidateID = @CandidateID;
            ----    END;

					--INSERT INTO AddressMaster 
				EXEC dbo.usp_IU_AddressMaster_SP 
	                 @Address1 = @Address1
					,@Address2 = @Address2
					,@ZIPCode = @ZIPCode
					,@AddressID = @AddressID
					,@ID = @ID OUTPUT	
			
			 --IF (@AddressID = 0  or NOT EXISTS (SELECT 1 FROM [AddressMaster] WITH(NOLOCK) WHERE  AddressID = @AddressID)) 
    --      insert 
    --        BEGIN 
    --            INSERT INTO [dbo].[AddressMaster] 
    --                        ([address1], 
    --                         [address2], 
    --                         [zipcodeid]) 
    --            VALUES      ( RTRIM(LTRIM(@Address1)), 
    --                          RTRIM(LTRIM(@Address2)), 
    --                          @ZIPCodeID ) 

    --            SET @ID=IDENT_CURRENT('AddressMaster') 
    --        END 
    --      update 
    --      ELSE 
    --        BEGIN 
    --            UPDATE [dbo].[AddressMaster] 
    --            SET    [address1] = RTRIM(LTRIM(@Address1)), 
    --                   [address2] = RTRIM(LTRIM(@Address2)), 
    --                   [zipcodeid] = @ZIPCodeID 
    --            WHERE  addressid = @AddressID 

    --            SET @ID=@AddressID 
    --        END	
        
        --SELECT @Address1, @Address2, @ZIPCode, @ID -- Toseef check

		IF(	@ID<>0 and @ID is not null and NOT EXISTS (
					SELECT 1
						FROM CandidateContactTxn WITH(NOLOCK)
						WHERE CandidateID = @CandidateID
						)
					)
			BEGIN
				INSERT INTO [dbo].[CandidateContactTxn] (
					[AddressID]
					,[CandidateID]
					)
				VALUES (
					@ID
					,@CandidateID
					)
			END
	
			
			

			--ADD/UPDATE/DEL CANDIDATEPORTAL
			IF NOT EXISTS (
					SELECT 1
					FROM CandidatePortal WITH (NOLOCK)
					WHERE CandidateID = @CandidateID
					)
			BEGIN
				IF (
						@PortalNameID <> 0
						AND @PortalNameID IS NOT NULL
						--Commented by Nehal
						--AND @PORTALRESUMEID <> ''
						--AND @PORTALRESUMEID IS NOT NULL
						)
					--INSERT
				BEGIN
					INSERT INTO [DBO].[CandidatePortal] (
						PortalNameID
						,PortalName
						,PORTALRESUMEID 
						,CANDIDATEID
						,CreatedBy
						)
					VALUES (
						@PortalNameID
						,@portalName
						,@PORTALRESUMEID --Commented by Nehal
						,@CANDIDATEID
						,@CreatedOrModifiedBy
						)
				END
			END
					--update
			ELSE
				BEGIN
					UPDATE [DBO].[CANDIDATEPORTAL]
						SET PortalNameID = @PortalNameID
							,PORTALRESUMEID = @PORTALRESUMEID --Commented by Nehal
						WHERE CandidateID = @CandidateID				
				END

		  


			--ADD/UPDATE CANDIDATERESUME
			IF NOT EXISTS (
					SELECT 1
					FROM CandidateResume WITH (NOLOCK)
					WHERE CandidateID = @CandidateID
					)
			BEGIN
				--insert
				INSERT INTO [dbo].CandidateResume (
					ResumeLabel
					,ResumeContent
					,CreatedDate
					,CandidateID
					)
				VALUES (
					RTRIM(LTRIM(@ResumeLabel))
					,@ResumeContent
					,ISNULL(@CreatedDate,getdate())
					,@CandidateID
					)
			END
					--UPDATE
			ELSE
			BEGIN
				UPDATE [dbo].CandidateResume
				SET ResumeLabel = RTRIM(LTRIM(@ResumeLabel))
					,ResumeContent = @ResumeContent
					,CreatedDate = @CreatedDate
				WHERE CandidateID = @CandidateID
			END

			--ADD/UPDATE DISPALY CANDIDATERESUME
			IF NOT EXISTS (
					SELECT 1
					FROM DisplayCandidateResume WITH (NOLOCK)
					WHERE CandidateID = @CandidateID
					)
			BEGIN
				--insert
				INSERT INTO [dbo].DisplayCandidateResume (
					HTMLResumeContent
					,CandidateID
					)
				VALUES (
					@HTMLResumeContent
					,@CandidateID
					)
			END
					--UPDATE
			ELSE
			BEGIN
				UPDATE [dbo].DisplayCandidateResume
				SET HTMLResumeContent = @HTMLResumeContent
				WHERE CandidateID = @CandidateID
			END


			--ADD/UPDATE CandidateType Category
			


			--ADD/UPDATE/DEL CANDIDATEFLAG
			
			 --ADD/UPDATE DISPALY CandidateCategoryTxn 
			 IF @CandidateCategoryMasterID > 0
			 BEGIN
				   IF NOT EXISTS (
						   SELECT 1
						   FROM CandidateCategoryTxn WITH (NOLOCK)
						   WHERE CandidateID = @CandidateID
						   )
					
				   BEGIN 
					   --insert
					   INSERT INTO [dbo].CandidateCategoryTxn (
						   CandidateCategoryMasterID
						   ,CandidateID
						   )
					   VALUES (
						   @CandidateCategoryMasterID
						   ,@CandidateID
						   )
				   END
				   ELSE
				   BEGIN
					   ---- Update
					   UPDATE [dbo].CandidateCategoryTxn
					   SET CandidateCategoryMasterID = @CandidateCategoryMasterID
					   WHERE CandidateID = @CandidateID
				   END

			 END



			END

		--SELECT @CandidateID
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling        
        SELECT *FROM dbo.UDF_GetSPStatusAndMessage(0, 15);
	END CATCH;
END

GO

