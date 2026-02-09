CREATE PROCEDURE [Beta_usp_IU_ClubMaster]
-- =============================================
-- Author :	HARESH KYADA 
-- Create date	: 03/02/2021
-- Description	: Insert or update ClubMaster for individual 
-- =============================================
	@ClubID INT=0
	,@ClubName VARCHAR(100)=NULL
	,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT

		IF (@ClubName <> '' AND @ClubName IS NOT NULL)
			BEGIN
			IF (NOT EXISTS (
						SELECT 1
						FROM ClubMaster WITH (NOLOCK)
						WHERE ClubID= @ClubID
						)
					)
				BEGIN
					INSERT INTO [dbo].ClubMaster (ClubName,CompanyID)
					VALUES (@ClubName,@CompanyID)

					SET @ID = IDENT_CURRENT('ClubMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].ClubMaster
						SET ClubName = @ClubName							
					WHERE ClubID= @ClubID

					SET @ID = @ClubID
				END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0;
	END CATCH;
END

GO

