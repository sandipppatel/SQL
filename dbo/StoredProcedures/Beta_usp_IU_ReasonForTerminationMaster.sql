


CREATE PROCEDURE [Beta_usp_IU_ReasonForTerminationMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 16-08-2018
	-- Description	: Insert or update Reason For termination for individual 
	-- Parameters	: Exec [Beta_usp_IU_ReasonForTerminationMaster] 1,'Test',1
	-- =============================================
		@ReasonForTerminationID INT=0
		,@ReasonForTerminationText VARCHAR(100)=null
		,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF(@ReasonForTerminationText<>'' and @ReasonForTerminationText is not null)
		BEGIN

			IF ( @ReasonForTerminationID=0
				OR	NOT EXISTS (
						SELECT 1
						FROM ReasonForTerminationMaster
						WHERE ReasonForTerminationID = @ReasonForTerminationID
						)
					)
			BEGIN
				INSERT INTO [dbo].ReasonForTerminationMaster(ReasonForTerminationText,CompanyID)
				VALUES (RTRIM(LTRIM(@ReasonForTerminationText)),@CompanyID)

				SET @ID = IDENT_CURRENT('ReasonForTerminationMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].ReasonForTerminationMaster
				SET ReasonForTerminationText = RTRIM(LTRIM(@ReasonForTerminationText))
				,CompanyID=@CompanyID
				WHERE ReasonForTerminationID = @ReasonForTerminationID

				SET @ID = @ReasonForTerminationID
			END
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

