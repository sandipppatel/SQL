

CREATE PROCEDURE [Beta_usp_IU_HiringStatusMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update HiringStatusMaster for individual 
/*
   Parameters	: Exec [Usp_IU_HiringStatusMaster] 
					@HiringStatusID=1
					,@HiringStatusText=N'In progress'
*/
-- =============================================
@HiringStatusID INT = 0
,@HiringStatusText VARCHAR(100) = NULL
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF (@HiringStatusText<>''
		 And @HiringStatusText IS NOT NULL)
		 BEGIN
				IF (
						NOT EXISTS (
							SELECT 1
							FROM HiringStatusMaster WITH (NOLOCK)
							WHERE HiringStatusID = @HiringStatusID
							)
						)
				BEGIN
					INSERT INTO [dbo].HiringStatusMaster (HiringStatusText,CompanyID )
					VALUES (@HiringStatusText,@CompanyID )

					SET @ID = IDENT_CURRENT('HiringStatusMaster')
				END
				ELSE
				BEGIN
					UPDATE [dbo].HiringStatusMaster
						SET HiringStatusText = @HiringStatusText
							,CompanyID=@CompanyID
					WHERE HiringStatusID = @HiringStatusID

					SET @ID = @HiringStatusID
				END

			SELECT @ID
		END
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0;
	END CATCH;
END

GO

