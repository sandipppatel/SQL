

CREATE PROCEDURE [dbo].[Usp_SC_JobSeeker_IU_BasicInformation]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 09 SEPT 2022
-- Description	: Insert or Update job seeker basic information
/* HISTORY
-- 1.		2023-08-07			Suchit			Candidate Code Feature Added
*/
-- =============================================
@CandidateID INT=0
,@FirstName VARCHAR(50)=NULL
,@MiddleName VARCHAR(30)=NULL
,@LastName VARCHAR(50)=NULL
,@Birthdate DATETIME=NULL
,@Mobile VARCHAR(20)=NULL
,@Email VARCHAR(255)=NULL
,@Password VARCHAR(200)
,@Address1 VARCHAR(200)=NULL
,@Address2 VARCHAR(200)=NULL
,@CityID INT=NULL
,@ZIPCodeID INT = 0
,@CountryID INT=0
,@ZIPCode VARCHAR(8)=NULL
,@CityName VARCHAR(100) = NULL
,@StateName VARCHAR(100) = NULL

,@IsEmail BIT=0
,@IsPhone BIT=0
,@IsSMS BIT=0
,@ContactName VARCHAR(100)=NULL
,@ContactNumber VARCHAR(20)=NULL
,@RelationshipOfContact VARCHAR(50)=NULL
,@CandidateSourceMasterID INT=12 -- SourceAbled Portal -- required to changed based on database envirement
,@CompanyID INT=1
,@Over18Age BIT = NULL
,@PasswordHashEncoded NVARCHAR(4000) = NULL
,@Salt AS VARBINARY(32) = NULL	
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		DECLARE @ID INT=0
		DECLARE @AddressID INT=0

		IF OBJECT_ID('tempdb..#ZipcodeTemp') IS NOT NULL
			BEGIN
				DROP TABLE #ZipcodeTemp;
			END;


		IF(@CandidateID=0)
			BEGIN 
				SELECT @CandidateID=CandidateID FROM CandidateMaster WITH(NOLOCK) WHERE Email=@Email
			END

		IF(@CandidateID=0)
			BEGIN
				INSERT INTO CandidateMaster(FirstName
					,MiddleName
					,LastName
					,Birthdate
					,Email
					,VerifiedByEmail
					,ProfileUpdatedOn
					,Password
					,Mobile
					,CreatedDate
					,CompanyID
					,ProfileUpdateDateByCandidate
					,CandidateSourceMasterID
					,CountryID
					,CityID
					,IsRAR
					,Over18Age
					,PasswordHashEncoded
					,Salt)
				VALUES(@FirstName
					,@MiddleName
					,@LastName
					,@Birthdate
					,@Email
					,1
					,GETDATE()
					,@Password
					,@Mobile
					,GETDATE()
					,@CompanyID
					,GETDATE()
					,@CandidateSourceMasterID
					,@CountryID
					,@CityID
					,0
					,@Over18Age
					,@PasswordHashEncoded
					,@Salt
				)
				
				SET @CandidateID = IDENT_CURRENT('CandidateMaster');

				-- START: Candidate Code 
			DECLARE @FL CHAR(1)
				   ,@LL CHAR(1)
				   ,@Code VARCHAR(100);
			DECLARE @L INT = 0;

			IF @FirstName IS NOT NULL
				AND @FirstName <> ''
			BEGIN
				SET @FL = UPPER((SELECT
						SUBSTRING(RTRIM(LTRIM(@FirstName)), 0, 2))
				);
			END;
			IF @LastName IS NOT NULL
				AND @LastName <> ''
			BEGIN
				SET @LL = UPPER((SELECT
						SUBSTRING(RTRIM(LTRIM(@LastName)), 0, 2))
				);
			END;

			SET @L =
			CASE
				WHEN @CandidateID <> 0 THEN (SELECT
							LEN(@CandidateID))
				ELSE 0
			END;

			SET @Code = (SELECT
					(@FL + SUBSTRING(CONVERT(VARCHAR(255), NEWID()), 0, (8 - @L)) + @LL) + CAST(@CandidateID AS VARCHAR));
			IF EXISTS (SELECT
						1
					FROM CandidateMaster WITH (NOLOCK)
					WHERE CandidateCode = @Code)
			BEGIN
				SET @Code = (SELECT
						(@FL + SUBSTRING(CONVERT(VARCHAR(255), NEWID()), 0, (8 - @L)) + @LL) + CAST(@CandidateID AS VARCHAR));
			END;
			IF (SELECT
						CandidateCode
					FROM CandidateMaster WITH (NOLOCK)
					WHERE CandidateID = @CandidateID)
				IS NULL
				OR (SELECT
						CandidateCode
					FROM CandidateMaster WITH (NOLOCK)
					WHERE CandidateID = @CandidateID)
				= ''
			BEGIN
				UPDATE [dbo].[CandidateMaster]
				SET CandidateCode = @Code
				WHERE CandidateID = @CandidateID;
			END;
			-- END: Candidate Code
			END
		ELSE
			BEGIN
				UPDATE CandidateMaster 
					SET FirstName=@FirstName
					,MiddleName=@MiddleName
					,LastName=@LastName
					,Birthdate=@Birthdate
					,ProfileUpdatedOn=GETDATE()
					,Mobile=@Mobile
					,ProfileUpdateDateByCandidate=GETDATE()
					,CandidateSourceMasterID=@CandidateSourceMasterID
					,CountryID=@CountryID
					,CityID=@CityID
					,Over18Age = @Over18Age
				WHERE CandidateID=@CandidateID
			END
		
		IF(@CandidateID>0)
			BEGIN
			IF(@ZIPCodeID = 0 OR @ZIPCodeID IS NULL)
			BEGIN
				SELECT @ZIPCodeID = ZipCodeID FROM [dbo].[vw_SC_ZIPCodeMasterDetail] WITH(NOLOCK)
					WHERE ZIPCode = @ZIPCode AND CountryID = @CountryID;
					 
			END;					
				IF(@ZIPCodeID>0 )
					BEGIN
						--Candidate Address 
						EXEC Usp_SC_JobSeeker_IU_Address
							@CompanyID
							,@CandidateID	 
							,@Address1
							,@Address2
							,@ZIPCodeID
							,@AddressID OUTPUT
					END
				ELSE
					BEGIN
						IF(@CountryID>0)
							BEGIN
								DECLARE @CountryName VARCHAR(100),@CountryShortName VARCHAR(3),@StateShortName VARCHAR(3)=''

								SELECT @CountryName=CountryName,@CountryShortName=CountryShortName FROM CountryMaster WITH(NOLOCK)
									WHERE CountryID=@CountryID
								
								
								CREATE TABLE #ZipcodeTemp(ZIPCodeID INT)	
								INSERT INTO #ZipcodeTemp 
								EXEC Usp_SC_IU_ZIPCodeMaster
									@ZIPCodeID
									,@ZIPCode
									,@CityName
									,@StateName
									,@StateShortName
									,@CountryName
									,@CountryShortName
									,NULL
									,NULL
									,NULL
									,NULL
								IF EXISTS( SELECT 1 FROM #ZipcodeTemp)
									BEGIN
										SELECT @ZIPCodeID=ZIPCodeID FROM #ZipcodeTemp
											--Candidate Address 
										EXEC Usp_SC_JobSeeker_IU_Address
											@CompanyID
											,@CandidateID	 
											,@Address1
											,@Address2
											,@ZIPCodeID
											,@AddressID OUTPUT
									END
							END
					END
				--end of address

				--preffered communication
				IF NOT EXISTS(SELECT 1 FROM CandidatePreferredCommunication WITH(NOLOCK) WHERE CandidateID=@CandidateID)
					BEGIN
						INSERT INTO CandidatePreferredCommunication(CandidateID,IsEmail,IsPhone,IsSMS)
						VALUES(@CandidateID,@IsEmail,@IsPhone,@IsSMS)
					END
				ELSE
					BEGIN
						UPDATE CandidatePreferredCommunication
							SET IsEmail=@IsEmail
							,IsPhone=@IsPhone
							,IsSMS=@IsSMS
						WHERE CandidateID=@CandidateID
					END
				--End preffered communication

				--Alternate point of contact
				IF(LEN(ISNULL(@ContactName,''))>0 AND LEN(ISNULL(@ContactNumber,''))>0 OR LEN(ISNULL(@RelationshipOfContact,''))>0)
					BEGIN
						IF NOT EXISTS(SELECT 1 FROM CandidateAlternatePointOfContact WITH(NOLOCK) WHERE CandidateID=@CandidateID)
							BEGIN
								INSERT INTO CandidateAlternatePointOfContact(ContactName,ContactNumber,RelationshipOfContact,CandidateID,CompanyID)
								VALUES(@ContactName,@ContactNumber,@RelationshipOfContact,@CandidateID,@CompanyID)
							END
						ELSE
							BEGIN
								UPDATE CandidateAlternatePointOfContact
								SET ContactName=@ContactName
									,ContactNumber=@ContactNumber
									,RelationshipOfContact=@RelationshipOfContact
								WHERE CandidateID=@CandidateID
							END
					END				
				--END Alternate point of contact
			END
		SELECT @CandidateID
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

