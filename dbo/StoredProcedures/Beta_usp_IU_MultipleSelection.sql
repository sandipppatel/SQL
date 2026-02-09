CREATE PROCEDURE [Beta_usp_IU_MultipleSelection]
--=====================================================
-- Author		: Haresh Kyada
-- Created On	: 1/12/2018
-- Description	: [Beta_usp_IU_MultipleSelection]
-- Parameters	: EXEC  [dbo].[Beta_usp_IU_MultipleSelection]0,2,1078,16361				
--=====================================================
	@MultipleSelectionID INT = 0
	,@ActionTaken INT = 1	
	,@UserID INT = 0
	,@SelectionID INT = 0
	,@CompanyID TINYINT = 0
	,@ID INT OUTPUT	
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
			IF NOT EXISTS (SELECT 1 
							FROM MultipleSelection  WITH (NOLOCK)
							WHERE SelectionID=@SelectionID 
								AND ActionTaken=@ActionTaken AND CompanyID=@CompanyID)
				BEGIN
					IF(NOT EXISTS (SELECT 1 
									FROM [dbo].MultipleSelection WITH (NOLOCK) 
									WHERE MultipleSelectionID = @MultipleSelectionID AND CompanyID=@CompanyID)) 
						BEGIN
							INSERT INTO [dbo].[MultipleSelection]
							(
								ActionTaken,
								ActionTakenDate,
								UserID,
								SelectionID,
								CompanyID
							)
							VALUES
							(
								@ActionTaken,
								GETDATE(),
								@UserID,
								@SelectionID
								,@CompanyID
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
								AND CompanyID=@CompanyID
						SET @ID = @MultipleSelectionID 
				END				
			--Select @ID	
			
			IF(@ActionTaken <> 7)
                 BEGIN
                     EXEC [dbo].[Beta_usp_IU_SelectionUserLogTxn]
                          @SelectionID,
                          @UserID,
                          @ActionTaken,                          
                          NULL,
						  @CompanyID
                 END;		
				 		
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

