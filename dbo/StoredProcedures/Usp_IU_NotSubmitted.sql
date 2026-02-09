
CREATE PROCEDURE [Usp_IU_NotSubmitted]
--================================================
-- Author		: Nehal
-- Created On	: 01/06/2015
-- Description	: [Usp_IU_NotSubmitted]

/*
   Parameters	:
			EXEC  [dbo].[Usp_IU_NotSubmitted]
				//Will provide you param soon		
*/

--================================================
	
@NotSubmittedID      INT          = 0,
@NotSubmittedComment VARCHAR(MAX) = NULL,
@UserID              INT          = 0,
@SelectionID         INT          = 0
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
                  8, -- Not Submitted Action Id
                  @UserID,
                  @SelectionID,
			   @MultipleSelectionID OUTPUT;
             
             IF(NOT EXISTS
               (
                   SELECT 1
                   FROM [dbo].NotSubmittedMaster WITH (NOLOCK)
                   WHERE MultipleSelectionID = @MultipleSelectionID
               ))
                 BEGIN
                     INSERT INTO [dbo].[NotSubmittedMaster]
                     (NotSubmittedComment,
                      MultipleSelectionID
                     )
                     VALUES
                     (@NotSubmittedComment,
                      @MultipleSelectionID
                     );
                     SET @ID = IDENT_CURRENT('NotSubmittedMaster');
                 END;
             ELSE
                 BEGIN
                     UPDATE [dbo].[NotSubmittedMaster]
                       SET
                           NotSubmittedComment = @NotSubmittedComment,
                           MultipleSelectionID = @MultipleSelectionID
                     WHERE MultipleSelectionID = @MultipleSelectionID;
                     SET @ID = @NotSubmittedID;
                 END;
             EXEC [dbo].[Usp_IU_SingleSelection]
                  8, -- Not Submitted Action Id
                  @SelectionID;
             SELECT @ID;
             COMMIT TRAN;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
		   ROLLBACK TRAN
         END CATCH;
     END;

GO

