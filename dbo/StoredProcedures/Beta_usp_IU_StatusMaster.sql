

CREATE PROCEDURE [Beta_usp_IU_StatusMaster]
	-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
	-- Description	: Insert or update StatusMaster for individual 
	/*Parameters	: Exec [Usp_IU_StatusMaster] 1,N'Open','Open Requirement'
*/
	-- =============================================
	@StatusID INT = 0
	,@StatusName VARCHAR(50) = NULL
	,@StatusDescription VARCHAR(100) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@StatusName <> ''
				AND @StatusName IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM StatusMaster WITH (NOLOCK)
						WHERE StatusID = @StatusID
						)
					)
				BEGIN
					INSERT INTO [dbo].StatusMaster (
						StatusName
						,StatusDescription
						,CompanyID 
						)
					VALUES (
						@StatusName
						,@StatusDescription
						,@CompanyID 
						)

					SET @ID = IDENT_CURRENT('StatusMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].StatusMaster
					SET StatusName = @StatusName
						,StatusDescription = @StatusDescription
						,CompanyID=@CompanyID
					WHERE StatusID = @StatusID

					SET @ID = @StatusID
				END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

