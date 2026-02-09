
CREATE PROCEDURE [Usp_IU_ClientDivision]
	-- =============================================
	-- Author: SANDIP PATEL
	-- Create date	: 03-Oct-17
	-- Description	: Insert or update ClientDivision for individual 
	/*Parameters	: Exec [Usp_IU_ClientDivision] "Test",1,1246
*/
	-- =============================================
	@ClientDivisionID INT = 0
	,@DivisionTypeText VARCHAR(255) = NULL
	,@ClientID INT = 0
	,@CreatedOrModifiedBy INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		 
		IF ( @ClientID <> 0 )
		BEGIN
			IF (@ClientDivisionID=0 OR
					NOT EXISTS (
						SELECT 1
						FROM ClientDivision WITH (NOLOCK)
						WHERE ClientDivisionID = @ClientDivisionID
						)
					)
			BEGIN
				INSERT INTO [dbo].ClientDivision (
					[DivisionTypeText]
					,ClientID
					,CreatedBy
					,CreatedDate
					)
				VALUES (
					@DivisionTypeText
					,@ClientID
					,@CreatedOrModifiedBy
					,GETDATE()
					)

				SET @ID = IDENT_CURRENT('ClientDivision')
			END
			ELSE
			BEGIN
				UPDATE [dbo].ClientDivision
				SET [DivisionTypeText] = @DivisionTypeText
					,ClientID = @ClientID
					,ModifiedBy = @CreatedOrModifiedBy
					,ModifiedDate = GETDATE()
				WHERE ClientDivisionID = @ClientDivisionID

				SET @ID = @ClientDivisionID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

