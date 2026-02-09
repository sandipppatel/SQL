



CREATE PROCEDURE [Usp_IU_MultipleSelection]
--=====================================================
-- Author		: Nehal
-- Created On	: 01/06/2015
-- Description	: [Usp_IU_MultipleSelection]
/*
	Parameters	:
			EXEC  [dbo].[Usp_IU_MultipleSelection]
			0,2,1078,16361
				//Will provide you param soon		
*/
--=====================================================
	@MultipleSelectionID int = 0
	,@ActionTaken INT = 1	
	,@UserID int = 0
	,@SelectionID int = 0
	,@ID INT OUTPUT	
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
			IF NOT EXISTS (SELECT 1 
							FROM MultipleSelection  WITH (NOLOCK)
							WHERE SelectionID=@SelectionID 
								AND ActionTaken=@ActionTaken)
				BEGIN
					IF(NOT EXISTS (SELECT 1 
									FROM [dbo].MultipleSelection WITH (NOLOCK) 
									WHERE MultipleSelectionID = @MultipleSelectionID)) 
						BEGIN
							INSERT INTO [dbo].[MultipleSelection]
							(
								ActionTaken,
								ActionTakenDate,
								UserID,
								SelectionID
							)
							VALUES
							(
								@ActionTaken,
								GETDATE(),
								@UserID,
								@SelectionID
							)
								SET @ID = IDENT_CURRENT('MultipleSelection')
						END	
				END
			ELSE
				BEGIN				 
					SELECT @MultipleSelectionID=MultipleSelectionID 
							FROM MultipleSelection  WITH (NOLOCK)
							WHERE SelectionID=@SelectionID and ActionTaken=@ActionTaken
						UPDATE [dbo].[MultipleSelection]
							SET ActionTaken = @ActionTaken,
								--ActionTakenDate = GETDATE(),
								UserID = @UserID,
								SelectionID = @SelectionID
							WHERE MultipleSelectionID = @MultipleSelectionID
						SET @ID = @MultipleSelectionID
				END				
			--Select @ID	
			
			IF(@ActionTaken <> 7)
                 BEGIN
                     EXEC [dbo].[Usp_IU_SelectionUserLogTxn]
                          @SelectionID,
                          @UserID,
                          @ActionTaken,                          
                          NULL;
                 END;		
				 		
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

