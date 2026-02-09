

CREATE PROCEDURE  [Usp_SC_IU_ZIPCodeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 12/13/2021
	-- Description	: check the country,state,city,zipcode table is entry not exists than insert new record and return zipcode id
	-- Parameters	: Exec [Usp_SC_IU_ZIPCodeMaster] 
	-- =============================================
	@ZIPCodeID INT = 0
	,@ZIPCode VARCHAR(8) = NULL
	,@CityName VARCHAR(100) = NULL
	,@StateName VARCHAR(100) = NULL
	,@StateShortName VARCHAR(3)=NULL
	,@CountryName	VARCHAR(100)=NULL
	,@CountryShortName	VARCHAR(3)=NULL
	,@Latitude NUMERIC(9, 6) = NULL
	,@Longitude NUMERIC(9, 6) = NULL
	,@Timezone INT = NULL
	,@DaylightSaving INT = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		DECLARE @CompanyID INT=1
			,@CountryID INT=0
			,@StateID INT=0
			,@CityID INT=0

		IF NOT EXISTS(SELECT 1 FROM CountryMaster WITH(NOLOCK) WHERE CountryName=@CountryName ) AND @CountryName IS NOT NULL
			BEGIN
				INSERT INTO CountryMaster(CountryName,CountryShortName,CompanyID)
				VALUES(@CountryName,@CountryShortName,@CompanyID)

				SET @CountryID=IDENT_CURRENT('CountryMaster')
			END
		ELSE
			BEGIN
				SELECT @CountryID=CountryID FROM CountryMaster WITH(NOLOCK) WHERE CountryName=@CountryName
			END
		IF(@CountryID>0)
			BEGIN
				IF NOT EXISTS(SELECT 1 FROM StateMaster SM WITH(NOLOCK) 
						INNER JOIN CountryMaster CM WITH(NOLOCK)
							ON SM.CountryID=CM.CountryID
						WHERE SM.StateName=@StateName AND CM.CountryName=@CountryName AND len(ISNULL(@StateName,''))>0)
					BEGIN
						INSERT INTO StateMaster(StateName,StateShortName,CountryID,CompanyID)
						VALUES(@StateName,@StateShortName,@CountryID,@CompanyID)

						SET @StateID=IDENT_CURRENT('StateMaster')
					END
				ELSE
					BEGIN
						SELECT @StateID=SM.StateID FROM StateMaster SM WITH(NOLOCK) 
						INNER JOIN CountryMaster CM WITH(NOLOCK)
							ON SM.CountryID=CM.CountryID
						WHERE SM.StateName=@StateName AND CM.CountryName=@CountryName
					END
				IF(@StateID>0)
					BEGIN
						IF NOT EXISTS(SELECT 1 FROM CityMaster Citys WITH(NOLOCK)
							INNER JOIN StateMaster SM WITH(NOLOCK) 
								ON Citys.StateID=SM.StateID
							INNER JOIN CountryMaster CM WITH(NOLOCK)
								ON SM.CountryID=CM.CountryID
							WHERE Citys.CityName=@CityName AND SM.StateName=@StateName AND CM.CountryName=@CountryName AND len(ISNULL(@CityName,''))>0)
						BEGIN
							INSERT INTO CityMaster(CityName,StateID,CompanyID)
							VALUES(@CityName,@StateID,@CompanyID)

							SET @CityID=IDENT_CURRENT('CityMaster')
						END
					ELSE
						BEGIN
							SELECT @CityID=Citys.CityID FROM CityMaster Citys WITH(NOLOCK)
							INNER JOIN StateMaster SM WITH(NOLOCK) 
								ON Citys.StateID=SM.StateID
							INNER JOIN CountryMaster CM WITH(NOLOCK)
								ON SM.CountryID=CM.CountryID
							WHERE Citys.CityName=@CityName AND SM.StateName=@StateName AND CM.CountryName=@CountryName
						END
					END
				IF(@CityID>0)
					BEGIN
						IF NOT EXISTS(SELECT 1 FROM  ZIPCodeMaster ZM WITH(NOLOCK) WHERE ZIPCode = RTRIM(LTRIM(@ZIPCode))
							AND CityID=@CityID)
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
								SET @ZIPCodeID = IDENT_CURRENT('ZIPCodeMaster')
							END
						ELSE
							BEGIN
								SELECT @ZIPCodeID=ZIPCodeID FROM ZIPCodeMaster ZM WITH(NOLOCK) 
								WHERE ZIPCode = RTRIM(LTRIM(@ZIPCode))
									AND CityID=@CityID
							END
					END
			END	

		SELECT @ZIPCodeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

