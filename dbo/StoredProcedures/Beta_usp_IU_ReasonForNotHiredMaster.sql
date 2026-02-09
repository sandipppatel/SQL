

CREATE PROCEDURE [Beta_usp_IU_ReasonForNotHiredMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 19-08-2018
	-- Description	: Insert or update Reason For Not hired for individual 
	-- Parameters	: Exec [Beta_usp_IU_ReasonForNotHiredMaster] 1,'Test',1
	-- =============================================
		@ReasonForNotHiredID INT=0
		,@ReasonForNotHiredText VARCHAR(100)=null
		,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF(@ReasonForNotHiredText<>'' and @ReasonForNotHiredText is not null)
		BEGIN

			IF ( @ReasonForNotHiredID=0
				OR	NOT EXISTS (
						SELECT 1
						FROM ReasonForNotHiredMaster
						WHERE ReasonForNotHiredID = @ReasonForNotHiredID
						)
					)
			BEGIN
				INSERT INTO [dbo].ReasonForNotHiredMaster(ReasonForNotHiredText,CompanyID)
				VALUES (RTRIM(LTRIM(@ReasonForNotHiredText)),@CompanyID)

				SET @ID = IDENT_CURRENT('ReasonForNotHiredMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].ReasonForNotHiredMaster
				SET ReasonForNotHiredText = RTRIM(LTRIM(@ReasonForNotHiredText))
				,CompanyID=@CompanyID
				WHERE ReasonForNotHiredID = @ReasonForNotHiredID

				SET @ID = @ReasonForNotHiredID
			END
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

