
CREATE PROCEDURE [Usp_IU_Withdraw]
	
/*
Author		: Nehal
Created On	: 01/06/2015
Description	: [Usp_IU_Withdraw]
Parameters	:
			EXEC  [dbo].[Usp_IU_Withdraw]
				//Will provide you param soon		
*/
    
@WithdrawID      INT          = 0,
@Withdrawcomment VARCHAR(MAX) = '',
@UserID          INT          = 0,
@SelectionID     INT          = 0
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             DECLARE @ID INT;
             DECLARE @MultipleSelectionID INT= 0;
             BEGIN TRAN;
             EXEC [dbo].[Usp_IU_MultipleSelection]
                  0,
                  10, -- Withdraw Action Id
                  @UserID,
                  @SelectionID,
			   @MultipleSelectionID OUTPUT;
             
             IF(NOT EXISTS
               (
                   SELECT 1
                   FROM [dbo].WithdrawMaster WITH (NOLOCK)
                   WHERE MultipleSelectionID = @MultipleSelectionID
               ))
                 BEGIN
                     INSERT INTO [dbo].[WithdrawMaster]
                     (WithdrawComment,
                      MultipleSelectionID
                     )
                     VALUES
                     (@Withdrawcomment,
                      @MultipleSelectionID
                     );
                     SET @ID = IDENT_CURRENT('WithdrawMaster');
                 END;
             ELSE
                 BEGIN
                     UPDATE [dbo].[WithdrawMaster]
                       SET
                           WithdrawComment = @Withdrawcomment,
                           MultipleSelectionID = @MultipleSelectionID
                     WHERE MultipleSelectionID = @MultipleSelectionID;
                     SET @ID = @WithdrawID;
                 END;
             EXEC [dbo].[Usp_IU_SingleSelection]
                  10, -- Withdraw Action Id
                  @SelectionID;
             SELECT @ID;
             COMMIT TRAN;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             ROLLBACK TRAN;
         END CATCH;
     END;

GO

