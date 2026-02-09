
CREATE PROCEDURE [Usp_IU_Shortlisted]
--==============================================
--	Author		: Nehal
--	Created On	: 01/06/2015
--	Description	: [Usp_IU_Shortlisted]

/*
	Parameters	:
			EXEC  [dbo].[Usp_IU_Shortlisted]
				//Will provide you param soon		
*/

--==============================================

@ShortlistedID            INT          = 0,
@ShortlistedStatusComment VARCHAR(MAX) = NULL,
@ShortlistedStatus        TINYINT      = 0,
@UserID                   INT          = 0,
@SelectionID              INT          = 0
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
                  4, -- Shortlisted Action Id
                  @UserID,
                  @SelectionID,
			   @MultipleSelectionID OUTPUT;
             
             IF(NOT EXISTS
               (
                   SELECT 1
                   FROM [dbo].[ShortlistedMaster] WITH (NOLOCK)
                   WHERE MultipleSelectionID = @MultipleSelectionID
               ))
                 BEGIN
                     INSERT INTO [dbo].[ShortlistedMaster]
                     (ShortlistedStatusComment,
                      ShortlistedStatus,
                      MultipleSelectionID
                     )
                     VALUES
                     (@ShortlistedStatusComment,
                      @ShortlistedStatus,
                      @MultipleSelectionID
                     );
                     SET @ID = IDENT_CURRENT('ShortlistedMaster');
                 END;
             ELSE
                 BEGIN
                     UPDATE [dbo].[ShortlistedMaster]
                       SET
                           ShortlistedStatusComment = @ShortlistedStatusComment,
                           ShortlistedStatus = @ShortlistedStatus,
                           MultipleSelectionID = @MultipleSelectionID
                     WHERE MultipleSelectionID = @MultipleSelectionID;
                     SET @ID = @ShortlistedID;
                 END;
             EXEC [dbo].[Usp_IU_SingleSelection]             
                  4, -- Shortlisted Action Id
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

