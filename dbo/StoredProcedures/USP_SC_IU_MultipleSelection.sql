
CREATE PROCEDURE [USP_SC_IU_MultipleSelection]
--=====================================================  
-- Author  : Sunil Patel  
-- Created On : 20th May 2022  
-- Description : [USP_SC_IU_MultipleSelection]  
/*  
 Parameters :  
   EXEC  [dbo].[USP_SC_IU_MultipleSelection]  
   0,2,1078,16361  
    //Will provide you param soon    
*/

/* HISTORY
Suchit		17-03-2025		Company ID added
*/
--=====================================================  
@MultipleSelectionID INT = 0
, @ActionTaken INT = 1
, @UserID INT = 0
, @SelectionID INT = 0
, @CompanyID INT = 1
, @ID INT OUTPUT
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
		SET NOCOUNT ON
		IF NOT EXISTS (SELECT
					1
				FROM MultipleSelection WITH (NOLOCK)
				WHERE SelectionID = @SelectionID
				AND ActionTaken = @ActionTaken)
		BEGIN
			IF (NOT EXISTS (SELECT
						1
					FROM [dbo].MultipleSelection WITH (NOLOCK)
					WHERE MultipleSelectionID = @MultipleSelectionID)
				)
			BEGIN
				INSERT INTO [dbo].[MultipleSelection] (ActionTaken,
				ActionTakenDate,
				UserID,
				SelectionID,
				CompanyID)
					VALUES (@ActionTaken, GETDATE(), @UserID, @SelectionID, @CompanyID)
				SET @ID = IDENT_CURRENT('MultipleSelection')
			END
		END
		ELSE
		BEGIN
			SELECT
				@MultipleSelectionID = MultipleSelectionID
			FROM MultipleSelection WITH (NOLOCK)
			WHERE SelectionID = @SelectionID
			AND ActionTaken = @ActionTaken
			IF @ActionTaken = 3
			BEGIN
				UPDATE [dbo].[MultipleSelection]
				SET ActionTaken = @ActionTaken
				   ,SelectionID = @SelectionID
				   ,CompanyID = @CompanyID
				WHERE MultipleSelectionID = @MultipleSelectionID
				SET @ID = @MultipleSelectionID
			END
			ELSE
			BEGIN
				UPDATE [dbo].[MultipleSelection]
				SET ActionTaken = @ActionTaken
				   ,UserID = @UserID
				   ,SelectionID = @SelectionID
				   ,CompanyID = @CompanyID

				WHERE MultipleSelectionID = @MultipleSelectionID
				SET @ID = @MultipleSelectionID
			END
		END
		--Select @ID        
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

