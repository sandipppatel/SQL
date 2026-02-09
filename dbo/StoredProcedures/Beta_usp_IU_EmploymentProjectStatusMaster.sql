

CREATE PROCEDURE [Beta_usp_IU_EmploymentProjectStatusMaster]
	-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 09/13/2017
-- Description	: Insert or update EmploymentProjectStatusMaster for individual 
-- =============================================
	@EmploymentProjectStatusID INT = 0
	,@EmploymentProjectStatusText VARCHAR(500) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@EmploymentProjectStatusText <> ''
				AND @EmploymentProjectStatusText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM EmploymentProjectStatusMaster WITH (NOLOCK)
						WHERE EmploymentProjectStatusMasterID = @EmploymentProjectStatusID
						)
					)
			BEGIN
				INSERT INTO [dbo].EmploymentProjectStatusMaster (EmploymentProjectStatusText,CompanyID)
				VALUES (RTRIM(LTRIM(@EmploymentProjectStatusText)),@CompanyID)

				SET @ID = IDENT_CURRENT('EmploymentProjectStatusMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].EmploymentProjectStatusMaster
				SET EmploymentProjectStatusText = RTRIM(LTRIM(@EmploymentProjectStatusText))
				,CompanyID=@CompanyID
				WHERE EmploymentProjectStatusMasterID = @EmploymentProjectStatusID

				SET @ID = @EmploymentProjectStatusID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

