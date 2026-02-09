    
CREATE PROCEDURE[Usp_SC_IU_Withdraw]    
--==============================================    
/*    
 Author  : Aravindhan    
 Created On : 22 AUG 2022    
 Description : insert into Withdraw or move candidate on withdraw status/stage    
 Parameters : EXEC [dbo].[Usp_SC_IU_Withdraw]    
        
*/    
--==============================================    
@WithdrawID      INT          = 0,    
@Withdrawcomment VARCHAR(MAX) = NULL,    
@UserID INT=0,    
@SelectionID INT=0,    
@CompanyID INT=1    
AS    
     BEGIN    
         BEGIN TRY    
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
            SET NOCOUNT ON;    
            DECLARE @ID INT;    
            DECLARE @MultipleSelectionID INT= 0;                 
                
   BEGIN TRAN;    
                
   EXEC [dbo].[USP_SC_IU_MultipleSelection]    
                0,                      
                10,-- Withdraw Action    
                @UserID,   
                @SelectionID, 
				@CompanyID,  
    @MultipleSelectionID OUTPUT;    
    
    
       IF NOT EXISTS(SELECT 1 FROM [dbo].WithdrawMaster WITH (NOLOCK)  WHERE MultipleSelectionID = @MultipleSelectionID)                   
      BEGIN    
       INSERT INTO [dbo].[WithdrawMaster]    
       (WithdrawComment,    
        MultipleSelectionID   ,
		CompanyID
       )    
       VALUES    
       (@Withdrawcomment,    
        @MultipleSelectionID,
		@CompanyID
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
    
   EXEC [dbo].[USP_SC_IU_SingleSelection]                 
    10 -- Withdraw Action Id    
                ,@SelectionID                
    ,@CompanyID;    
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

