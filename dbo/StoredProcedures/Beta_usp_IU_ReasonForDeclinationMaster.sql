

CREATE PROCEDURE [Beta_usp_IU_ReasonForDeclinationMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 16-08-2017
	-- Description	: Insert or update ReasonForDeclinationMaster for individual 
	-- Parameters	: Exec [Beta_usp_IU_ReasonForDeclinationMaster] 1,'Low pay rate',1
	-- =============================================
		@ReasonForDeclinationID INT=0
		,@ReasonForDeclinationText VARCHAR(100)=null
		,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF(@ReasonForDeclinationText<>'' and @ReasonForDeclinationText is not null)
		BEGIN

			IF ( @ReasonForDeclinationID=0
				OR	NOT EXISTS (
						SELECT 1
						FROM ReasonForDeclinationMaster
						WHERE ReasonForDeclinationID = @ReasonForDeclinationID
						)
					)
			BEGIN
				INSERT INTO [dbo].ReasonForDeclinationMaster (ReasonForDeclinationText,CompanyID)
				VALUES (RTRIM(LTRIM(@ReasonForDeclinationText)),@CompanyID)

				SET @ID = IDENT_CURRENT('ReasonForDeclinationMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].ReasonForDeclinationMaster
				SET ReasonForDeclinationText = RTRIM(LTRIM(@ReasonForDeclinationText))
				,CompanyID=@CompanyID
				WHERE ReasonForDeclinationID = @ReasonForDeclinationID

				SET @ID = @ReasonForDeclinationID
			END
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

