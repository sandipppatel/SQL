

CREATE PROCEDURE [Beta_usp_IU_PriorityMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update PriorityMaster for individual 
/*
	Parameters	: Exec [Usp_IU_PriorityMaster] 1,N'High'
*/
-- =============================================
	@PriorityID INT = 0
	,@PriorityText VARCHAR(100) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@PriorityText <> ''
				AND @PriorityText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM PriorityMaster WITH (NOLOCK)
						WHERE PriorityID = @PriorityID
						)
					)
				BEGIN
					INSERT INTO [dbo].PriorityMaster (PriorityText,CompanyID )
					VALUES (@PriorityText,@CompanyID )

					SET @ID = IDENT_CURRENT('PriorityMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].PriorityMaster
						SET PriorityText = @PriorityText
							,CompanyID=@CompanyID
					WHERE PriorityID = @PriorityID

					SET @ID = @PriorityID
				END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

