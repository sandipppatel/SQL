  
CREATE PROCEDURE[Usp_SC_IU_OfferRejected]  
--==============================================  
/*  
 Author  : Aravindhan  
 Created On : 22 AUG 2022  
 Description : insert into Rejected or move to Rejected status/stage  
 Parameters : EXEC [dbo].[Usp_SC_IU_OfferRejected]  
      
*/  
--==============================================  
@RejectedID int = 0,  
@RejectedComment varchar(max) = NULL,  
@RejectedFromAction int = 0,   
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
                9, -- Rejected Action Id  
                @UserID,  
                @SelectionID,  
				@CompanyID,
    @MultipleSelectionID OUTPUT;  
  
  
  
     IF (NOT EXISTS (SELECT 1 FROM [dbo].RejectedMaster WITH(NOLOCK) WHERE MultipleSelectionID = @MultipleSelectionID))   
  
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
       
     SELECT @RejectedID=RejectedID FROM [RejectedMaster] WITH(NOLOCK) WHERE MultipleSelectionID = @MultipleSelectionID  
     SET @ID = @RejectedID  
    END   
  
       
   EXEC [dbo].[USP_SC_IU_SingleSelection]               
    9 -- Rejected Action Id  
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

