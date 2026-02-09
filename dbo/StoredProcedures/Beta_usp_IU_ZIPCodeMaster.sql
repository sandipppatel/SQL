



CREATE PROCEDURE [Beta_usp_IU_ZIPCodeMaster]
	-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 09/13/2017
	-- Description	: Insert or update ZIPCodeMaster for individual 
	-- Parameters	: Exec [Usp_IU_ZIPCodeMaster] 
	-- =============================================
	@ZIPCodeID INT = 0
	,@ZIPCode VARCHAR(12) = NULL
	,@CityID INT = 0
	,@CityName VARCHAR(100)=NULL	
	,@StateID INT = 0
	,@StateName VARCHAR(100)=NULL
	,@StateShortName VARCHAR(3)=NULL
	,@RegionID INT=0
	,@CountryID INT = 0
	,@Latitude NUMERIC(9, 6) = NULL
	,@Longitude NUMERIC(9, 6) = NULL
	,@Timezone INT = NULL
	,@DaylightSaving INT = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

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
		ELSE
			BEGIN
				UPDATE [dbo].ZIPCodeMaster
				SET ZIPCode = @ZIPCode
					,CityID = @CityID
					,Latitude = @Latitude
					,Longitude = @Longitude
					,Timezone = @Timezone
					,DaylightSaving = @DaylightSaving					
				WHERE ZIPCodeID = @ZIPCodeID
					AND CompanyID=@CompanyID

				SET @ID = @ZIPCodeID
			END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

