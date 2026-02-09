


CREATE PROCEDURE [Usp_IU_Rejected]
--==========================================
-- Author		: Nehal
-- Created On	: 01/06/2015
-- Description	: [Usp_IU_Rejected]
/*
	Parameters	:
			EXEC  [dbo].[Usp_IU_Rejected]
				//Will provide you param soon		
*/
--==========================================	
	@RejectedID int = 0
	,@RejectedComment varchar(max) = ''
	,@RejectedFromAction int = 0	
	,@UserID          INT          = 0
     ,@SelectionID     INT          = 0		
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
		DECLARE @MultipleSelectionID INT= 0;
             BEGIN TRAN;
             EXEC [dbo].[Usp_IU_MultipleSelection]
                  0,
                  9, -- Rejected Action Id
                  @UserID,
                  @SelectionID,
			   @MultipleSelectionID OUTPUT;
             
			IF(NOT EXISTS (SELECT 1 
							FROM [dbo].RejectedMaster WITH(NOLOCK) 
							WHERE MultipleSelectionID = @MultipleSelectionID)) 
				BEGIN
					INSERT INTO [dbo].[RejectedMaster]
					(						
						RejectedComment,
						RejectedFromAction,
						MultipleSelectionID
					)
					VALUES
					(						
						@RejectedComment,
						@RejectedFromAction,
						@MultipleSelectionID
					)
					SET @ID = IDENT_CURRENT('RejectedMaster')
				END	
			ELSE
				BEGIN
					UPDATE [dbo].[RejectedMaster]
						SET RejectedComment = @RejectedComment,
							RejectedFromAction = @RejectedFromAction,
							MultipleSelectionID = @MultipleSelectionID
						WHERE MultipleSelectionID = @MultipleSelectionID
					SET @ID = @RejectedID
				END	
				
			 EXEC [dbo].[Usp_IU_SingleSelection]
                  9, -- Rejected Action Id
                  @SelectionID;
             SELECT @ID;
             COMMIT TRAN;					
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		ROLLBACK TRAN
		--SELECT 0;
	END CATCH;
END

GO

