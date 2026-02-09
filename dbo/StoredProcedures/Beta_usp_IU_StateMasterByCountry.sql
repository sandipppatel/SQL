


CREATE PROCEDURE [Beta_usp_IU_StateMasterByCountry]
	-- =============================================
-- Author :Krutitur 
-- Create date	: 22/02/2023
	-- Description	: Insert or update StateMaster for individual  By Country
	/*Parameters	: Exec [Beta_usp_IU_StateMasterByCountry] 3,'Alabama','AL',1
*/
	-- =============================================
	@StateID INT = 0
	,@StateName VARCHAR(100) = NULL
	,@StateShortName VARCHAR(3) = NULL
	,@CountryID INT = 0
	,@RegionID INT = 0
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@StateName <> ''
				AND @StateName IS NOT NULL
				AND @StateShortName <> ''
				AND @StateShortName IS NOT NULL
				AND @CountryID <> 0
				AND @CountryID IS NOT NULL
				AND EXISTS (
						SELECT 1
						FROM CountryMaster WITH (NOLOCK)
						WHERE CountryID = @CountryID And CompanyID=@CompanyID
						)
				AND @RegionID <> 0
				AND @RegionID IS NOT NULL
				AND EXISTS (
						SELECT 1
						FROM RegionMaster WITH (NOLOCK)
						WHERE RegionID = @RegionID And CompanyID=@CompanyID
						)
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM StateMaster WITH (NOLOCK)
						WHERE StateID = @StateID And CompanyID=@CompanyID
						)
					)
			BEGIN

			if 	(
					NOT EXISTS (
						SELECT 1
						FROM StateMaster WITH (NOLOCK)
						WHERE StateName = @StateName And CountryID=@CountryID and RegionID = @RegionID and StateID not in(@StateID)
						)
					)
					begin 	
				INSERT INTO [dbo].StateMaster (
					StateName
					,StateShortName
					,CountryID
					,RegionID
					,CompanyID 
					)
				VALUES (
					@StateName
					,@StateShortName
					,@CountryID
					,@RegionID
					,@CompanyID 
					)

				SET @ID = IDENT_CURRENT('StateMaster')
				end 
				else 
				begin
				SET @ID = 0
				 end 
			END
			ELSE
			BEGIN
			if((select count(*)  StateID from StateMaster where StateName = @StateName -- and StateShortName = @StateShortName 
				and CountryID = @CountryID and RegionID = @RegionID and CompanyID=@CompanyID and StateID not in(@StateID) ) = 0)
				begin
				UPDATE [dbo].StateMaster
				SET StateName = @StateName
					,StateShortName = @StateShortName
					,CountryID = @CountryID
					,RegionID = @RegionID
					,CompanyID=@CompanyID
				WHERE StateID = @StateID

				SET @ID = @StateID
				end
				else
				begin
				SET @ID = 0
				end

			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

