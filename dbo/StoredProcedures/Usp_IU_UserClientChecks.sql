
CREATE PROCEDURE [Usp_IU_UserClientChecks]
	-- =============================================
	-- Author		: Nehal T
	-- Create date	: 25-Aug-17
	-- Description	: Insert or update User ClientChecks for individual 
	/*Parameters	: Exec [Usp_IU_UserClientChecks] 
*/
	-- =============================================
	@UserClientCheckID INT = 0
	,@ClientCheckID INT = 0
	,@OfferAcceptedID INT = 0
	,@IsChecked BIT = 0
	,@UserComment VARCHAR(MAX) = NULL
	,@CreatedOrModifiedBy INT = 0
	,@ClientDivisionID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		If (@ClientDivisionID = 0)
		BEGIN
			Set @ClientDivisionID = NULL;
		END
		
		IF (
				@ClientCheckID <> 0
				AND @ClientCheckID IS NOT NULL					
				)
		BEGIN
			IF (@UserClientCheckID=0 OR
					NOT EXISTS (
						SELECT 1
						FROM UserClientChecks WITH (NOLOCK)
						WHERE UserClientCheckID = @UserClientCheckID
						)
					)
			BEGIN
				INSERT INTO [dbo].UserClientChecks (					
					ClientCheckID	
					,OfferAcceptedID				
					,IsChecked
					,UserComment
					,CreatedBy
					,CreatedDate
					,ClientDivisionID
					)
				VALUES (					
					 @ClientCheckID	
					,@OfferAcceptedID				
					,@IsChecked
					,@UserComment
					,@CreatedOrModifiedBy
					,GETDATE()
					,@ClientDivisionID
					)

				SET @ID = IDENT_CURRENT('UserClientChecks')

			END
			ELSE
			BEGIN
				UPDATE [dbo].UserClientChecks
				SET ClientCheckID = @ClientCheckID
					,OfferAcceptedID = @OfferAcceptedID
					,IsChecked = @IsChecked
					,UserComment = @UserComment
					,ModifiedBy = @CreatedOrModifiedBy
					,ModifiedDate = GETDATE()
					,ClientDivisionID = @ClientDivisionID
				WHERE UserClientCheckID = @UserClientCheckID 

				SET @ID = @UserClientCheckID 
			END
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

