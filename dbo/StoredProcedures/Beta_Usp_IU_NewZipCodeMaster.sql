CREATE PROCEDURE [Beta_Usp_IU_NewZipCodeMaster]
--==============================================================
--Author		:	Sunil Jadhav
--Created Date	:	03-01-2025
--Description	: Insert New Zip code if not in table 
--Parameters	: Exec [Beta_Usp_IU_NewZipCodeMaster] 
--				   @ZIPCodeID  = 0
--				   ,@ZIPCode= '1234'
--				   ,@CityID  = 0
--				   ,@CityName ='xyz'	
--				   ,@StateID = 0
--				   ,@StateName ='abc'
--				   ,@StateShortName ='AB'
--				   ,@RegionID =0
--				   ,@CountryName  = 'India'
--				   ,@Latitude  = 40.7531326
--				   ,@Longitude = -75.124879
--				   ,@Timezone = NULL
--				   ,@DaylightSaving  = NULL
--				   ,@CompanyID =NULL
--==============================================================
--DECLARE 
	@ZIPCodeID INT = 0
	,@ZIPCode VARCHAR(12) = NULL
	,@CityID INT = 0
	,@CityName VARCHAR(100)=NULL	
	,@StateID INT = 0
	,@StateName VARCHAR(100)=NULL
	,@StateShortName VARCHAR(3)=NULL
	,@RegionID INT=0
	,@CountryName VARCHAR(55) =NULL
	,@Latitude NUMERIC(9, 6) = NULL
	,@Longitude NUMERIC(9, 6) = NULL
	,@Timezone INT = NULL
	,@DaylightSaving INT = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
		DECLARE @CountryID INT = (SELECT CountryID From CountryMaster WHERE CountryName = @CountryName)

		IF(@StateID=0)
			BEGIN
				SELECT @StateID=StateID FROM StateMaster SM WITH(NOLOCK) WHERE  StateName=@StateName
					AND CompanyID=@CompanyID
				IF(@StateID=0)
					BEGIN
						INSERT INTO StateMaster(StateName,StateShortName,CountryID,RegionID,CompanyID)
						SELECT @StateName,@StateShortName,@CountryID,@RegionID,@CompanyID

						SET @StateID=IDENT_CURRENT('StateMaster')
					END
			END
		IF(@CityID=0 AND @StateID>0)
			BEGIN
				SELECT @CityID=CityID FROM CityMaster WITH(NOLOCK) WHERE CityName=@CityName 
				AND StateID=@StateID 
				AND CompanyID=@CompanyID
				IF(@CityID=0)
					BEGIN
						INSERT INTO CityMaster(CityName,StateID,CompanyID)
						SELECT @CityName,@StateID,@CountryID
						SET @CityID=IDENT_CURRENT('CityMaster')
					END
			END


		IF(@ZIPCodeID=0)
			BEGIN
				SELECT @ZIPCodeID = ZIPCodeID FROM ZIPCodeMaster WHERE ZIPCode = RTRIM(LTRIM(@ZIPCode))
					AND CityID=@CityID
					AND CompanyID=@CompanyID
			END

		IF(@ZIPCodeID=0)
			BEGIN
				INSERT INTO [dbo].ZIPCodeMaster (
					ZIPCode
					,CityID
					,Latitude
					,Longitude
					,Timezone
					,DaylightSaving
					,CompanyID
					)
				VALUES (
					@ZIPCode
					,@CityID
					,@Latitude
					,@Longitude
					,@Timezone
					,@DaylightSaving
					,@CompanyID
					)
				SET @ID = IDENT_CURRENT('ZIPCodeMaster')
			END

SELECT @ID
        SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling		
	END CATCH;
END

GO

