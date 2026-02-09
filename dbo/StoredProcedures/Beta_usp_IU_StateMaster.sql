

CREATE PROCEDURE [Beta_usp_IU_StateMaster]
	-- =============================================
	-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
	-- Description	: Insert or update StateMaster for individual 
	/*Parameters	: Exec [Usp_IU_StateMaster] 3,'Alabama','AL',1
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
			END
			ELSE
			BEGIN
				UPDATE [dbo].StateMaster
				SET StateName = @StateName
					,StateShortName = @StateShortName
					,CountryID = @CountryID
					,RegionID = @RegionID
					,CompanyID=@CompanyID
				WHERE StateID = @StateID

				SET @ID = @StateID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

