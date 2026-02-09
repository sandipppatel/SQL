

CREATE PROCEDURE [Usp_SC_Iu_CandidateAttribute]        
-- =============================================        
-- Author:  Suchit Khunt        
-- Create date: 2024-08-28        
-- Description: Add/Update candidate attribute        
-- =============================================        
@CandidateAttributeID AS INT,        
@CandidateID AS INT,        
@AttributeName AS NVARCHAR(200),        
@AttributeValue AS NVARCHAR(MAX),        
@IpAddress AS VARCHAR(15),        
@BrowserInfo AS NVARCHAR(MAX),        
@UserId AS INT = NULL        
AS        
BEGIN        
 SET NOCOUNT ON;        
 BEGIN TRY        
  IF NOT EXISTS (SELECT TOP 1        
     *        
    FROM CandidateAttribute WITH (NOLOCK)        
    WHERE CandidateID = @CandidateID AND AttributeName = @AttributeName AND IpAddress = @IpAddress)        
  BEGIN        
   BEGIN TRANSACTION;        
   INSERT INTO [dbo].[CandidateAttribute] ([CandidateID]        
   , [AttributeName]        
   , [AttributeValue]        
   , [IpAddress]        
   , [BrowserInfo]        
   , [CreatedDate]        
   , [CreatedBy])        
    VALUES (@CandidateID, @AttributeName, @AttributeValue, @IpAddress, @BrowserInfo, GETDATE(), @UserId);        
   COMMIT TRANSACTION;        
   SET @CandidateAttributeID = IDENT_CURRENT('CandidateAttribute');        
  END;        
  ELSE        
  BEGIN        
   UPDATE [dbo].[CandidateAttribute]        
   SET [AttributeName] = @AttributeName        
      ,[AttributeValue] = @AttributeValue        
      ,[UpdatedDate] = GETDATE()        
      ,[UpdatedBy] = @UserId        
   WHERE CandidateID = @CandidateID AND AttributeName = @AttributeName;      
       
   SET @CandidateAttributeID = (SELECT TOP 1 CandidateAttributeID FROM CandidateAttribute WHERE CandidateID = @CandidateID AND AttributeName = @AttributeName);      
    
  END;        
        
  SELECT        
   @CandidateAttributeID;        
 END TRY        
 BEGIN CATCH        
  IF @@trancount > 0        
   ROLLBACK TRANSACTION;        
  EXEC uspErrorHandling;        
 END CATCH;        
 SET NOCOUNT OFF;        
END

GO

