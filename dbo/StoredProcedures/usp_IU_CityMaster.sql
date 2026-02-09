CREATE PROCEDURE [usp_IU_CityMaster]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 18-01-2016
	-- Description	: Insert or update CityMaster for individual 
	/* Parameters	: Exec [Usp_IU_CityMaster] 
						@CityID=1
						,@CityName=N'Abbeville'
						,@StateID=3
	*/
	-- =============================================
	@CityID INT=0
	,@CityName VARCHAR(100)=null
	,@StateID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF (@CityName<>'' 
			AND @CityName IS NOT NULL 
			AND @StateID<>0
			AND EXISTS (SELECT 1 FROM StateMaster WITH(NOLOCK) WHERE StateID = @StateID))
		BEGIN		
			IF (@CityID=0 OR NOT EXISTS (SELECT 1 FROM CityMaster WITH(NOLOCK) WHERE CityID = @CityID))
			BEGIN
				INSERT INTO [dbo].CityMaster (
				CityName
				,StateID
				)
			VALUES (
				RTRIM(LTRIM(@CityName))
				,@StateID
				)

				SET @ID = IDENT_CURRENT('CityMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].CityMaster
				SET CityName = RTRIM(LTRIM(@CityName))
					,StateID = @StateID
				WHERE CityID = @CityID

				SET @ID = @CityID
			END			
		END
	SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

