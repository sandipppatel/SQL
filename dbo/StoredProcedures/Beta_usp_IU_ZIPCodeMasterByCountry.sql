



CREATE PROCEDURE [Beta_usp_IU_ZIPCodeMasterByCountry]
	-- =============================================
	-- Author :Kruti Tur 
	-- Create date	: 22/02/2023
	-- Description	: Insert or update ZIPCodeMaster for individual 
	-- Parameters	: Exec [Usp_IU_ZIPCodeMasterByCountry] 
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
				SELECT @StateID=StateID FROM StateMaster SM WITH(NOLOCK) WHERE  StateName=@StateName and CountryID = @CountryID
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
				SELECT top 1 @CityID=CityID FROM CityMaster WITH(NOLOCK) WHERE CityName=@CityName 
				AND StateID=@StateID 
				AND CompanyID=@CompanyID
				IF(@CityID=0)
					BEGIN
						INSERT INTO CityMaster(CityName,StateID,CompanyID)
						SELECT @CityName,@StateID,@CompanyID
						SET @CityID=IDENT_CURRENT('CityMaster')
					END
			END


		--IF(@ZIPCodeID=0)
		--	BEGIN
		--		SELECT @ZIPCodeID = ZIPCodeID FROM ZIPCodeMaster WHERE ZIPCode = RTRIM(LTRIM(@ZIPCode))
		--			AND CityID=@CityID
		--			AND CompanyID=@CompanyID
		--	END

		IF(@ZIPCodeID=0)
			BEGIN
			if
			(NOT EXISTS (SELECT 1 FROM ZIPCodeMaster WITH(NOLOCK) WHERE ZIPCode=@ZIPCode and CityID = @CityID And Latitude=@Latitude and Longitude = @Longitude 
			
			and CompanyID = @CompanyID and ZIPCodeID not in (@ZIPCodeID)
			))
			begin		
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
			else 
			begin
			 SET @ID = 0
			end 
			end 
		ELSE
			BEGIN
			if((select COUNT(*) from ZIPCodeMaster where ZIPCode = @ZIPCode and CityID = @CityID  and ZIPCodeID not in (@ZIPCodeID) ) = 0) --and Latitude = @Latitude and Longitude = @Longitude and Timezone = @Timezone and DaylightSaving = @DaylightSaving
				begin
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
				end 
				else 
				begin
				set @ID = 0
				end 
			END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

