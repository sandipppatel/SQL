CREATE PROCEDURE [usp_IU_EmploymentProjectStatusMaster]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: Insert or update EmploymentProjectStatusMaster for individual 
	/*
	Parameters	: Exec [Usp_IU_EmploymentProjectStatusMaster]
						@EmploymentProjectStatusMasterID=1
						,@EmploymentProjectStatusText=N'Current'
*/
	-- =============================================
	@EmploymentProjectStatusMasterID INT = 0
	,@EmploymentProjectStatusText VARCHAR(500) = NULL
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
						WHERE EmploymentProjectStatusMasterID = @EmploymentProjectStatusMasterID
						)
					)
			BEGIN
				INSERT INTO [dbo].EmploymentProjectStatusMaster (EmploymentProjectStatusText)
				VALUES (RTRIM(LTRIM(@EmploymentProjectStatusText)))

				SET @ID = IDENT_CURRENT('EmploymentProjectStatusMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].EmploymentProjectStatusMaster
				SET EmploymentProjectStatusText = RTRIM(LTRIM(@EmploymentProjectStatusText))
				WHERE EmploymentProjectStatusMasterID = @EmploymentProjectStatusMasterID

				SET @ID = @EmploymentProjectStatusMasterID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

