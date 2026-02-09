

CREATE PROCEDURE [Usp_SC_CaseManagement_Iu_TicketCategoryMaster]      
-- =============================================      
-- Author:  Suchit Khunt      
-- Create date: 09-06-2024      
-- Description: Insert/Update ticket category       
-- =============================================      
@TicketCategoryMasterID AS INT = NULL,      
@CategoryName AS NVARCHAR(500),      
@CreatedBy AS INT = NULL,      
@ClientID AS INT = NULL      
AS      
BEGIN      
SET NOCOUNT ON;      
 BEGIN TRY       
  IF NOT EXISTS (SELECT TOP 1 * FROM CaseManagementTicketCategoryMaster WITH(NOLOCK) WHERE CaseManagementTicketCategoryMasterID = @TicketCategoryMasterID)      
  BEGIN      
   BEGIN TRANSACTION;       
     INSERT INTO [dbo].[CaseManagementTicketCategoryMaster]      
            ([CategoryName]      
            ,[CreatedDate]      
            ,[CreatedBy]      
            ,[ClientID])      
      VALUES      
            (@CategoryName      
            ,GETDATE()      
            ,@CreatedBy      
            ,@ClientID)      
   COMMIT TRANSACTION;      
   SET @TicketCategoryMasterID = IDENT_CURRENT('CaseManagementTicketCategoryMaster');      
  END;      
  ELSE      
  BEGIN      
   BEGIN TRANSACTION;       
    UPDATE [dbo].[CaseManagementTicketCategoryMaster]      
       SET [CategoryName] = @CategoryName, ClientID = @ClientID       
     WHERE CaseManagementTicketCategoryMasterID = @TicketCategoryMasterID      
   COMMIT TRANSACTION;      
  END;      
  SELECT @TicketCategoryMasterID;      
 END TRY      
 BEGIN CATCH      
     IF @@TRANCOUNT > 0      
         ROLLBACK TRANSACTION;      
     EXEC uspErrorHandling;      
 END CATCH;      
SET NOCOUNT OFF;      
END

GO

