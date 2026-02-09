  
  
        
        
CREATE PROCEDURE [dbo].[Usp_SC_DefaultApprove_Employer]        
-- =============================================        
-- Author:  Suchit Khunt        
-- Create date: 30-05-2025        
-- Description: Approve default employer and user        
-- EXEC Usp_SC_DefaultApprove_Employer 483, 'suchit@emp-01.com'
-- 29/6/25 Vaibhavi To update IsActive = 1 for clientmaster
-- =============================================        
@ClientID AS INT = NULL,        
@Email AS VARCHAR(500) = NULL         
AS        
BEGIN        
SET NOCOUNT ON;        
 BEGIN TRY        
        
 DECLARE @UserID AS INT = NULL;        
 DECLARE @ClientHiringManagerID AS INT = NULL;        
        
SELECT        
 @UserID = UserID        
FROM UserMaster WITH (NOLOCK)        
WHERE UserEmail = @Email;        
        
SELECT        
 @ClientHiringManagerID = ClientHiringManagerID        
FROM ClientHiringManagerMaster WITH (NOLOCK)        
WHERE Email = @Email;        
       
        
        
IF NOT EXISTS (SELECT TOP 1        
   *        
  FROM ClientStatusTxn WITH (NOLOCK)        
  WHERE ClientID = @ClientID)        
BEGIN        
        
        
INSERT INTO [dbo].[ClientStatusTxn] ([ClientID]        
, [ClientStatusMasterId]        
, [Reason]        
, [CreatedDate]        
, [CreatedBy]        
, [LinkID])        
 VALUES (@ClientID, 2, 'Default Approved', GETDATE(), @UserID, NEWID());        
         
END;     
ELSE    
BEGIN     
UPDATE [ClientStatusTxn] SET ClientStatusMasterId = 2,  Reason = 'Default Approved', LinkID = NEWID()    
WHERE ClientID = @ClientID AND ClientStatusMasterId = 1 AND Reason IS NULL AND LinkID IS NULL;    
END;    
    
        
        
IF NOT EXISTS (SELECT TOP 1        
   *        
  FROM UserApprovalTxn WITH (NOLOCK)        
  WHERE UserID = @UserID)        
BEGIN        
        
        
INSERT INTO [dbo].[UserApprovalTxn] ([UserID]        
, [StatusID]        
, [ApprovedBy]        
, [ApprovedDate]        
, [LinkID])        
 VALUES (@UserID, 2, @UserID, GETDATE(), NEWID())        
        
END;         
        
      
        
IF NOT EXISTS (SELECT TOP 1        
   *        
  FROM ClientAccountTxn WITH (NOLOCK)        
  WHERE ClientID = @ClientID)        
BEGIN        
        
        
INSERT INTO [dbo].[ClientAccountTxn] ( [EmployerStatusID]        
, [ClientID]        
, [Reason]        
, [CreatedBy]      
, [CreatedDate]      
, [LinkID])        
 VALUES (1, @ClientID, 'Default Active', 1, GETDATE(), NEWID())        
        
      
END;        
       
   
IF NOT EXISTS (SELECT TOP 1        
   *        
  FROM CandidateAppVerification WITH (NOLOCK)        
  WHERE VerificationEmail = @Email)        
BEGIN        
        
        
INSERT INTO [dbo].[CandidateAppVerification] ( [EmailCode]        
, [IsVerify]        
, [VerificationDate]        
, [EntryDate]      
, [CompanyID]      
, [VerificationEmail]  
, [VerificationType]  
, [LinkID])        
 VALUES ('000000', 1, GETDATE(), GETDATE(), 1, @Email, 1, NEWID());        
        
      
END;   
  
UPDATE ClientMaster SET IsActive = 1 WHERE ClientID = @ClientID;
    
      
SELECT @UserID;        
        
END TRY        
BEGIN CATCH        
EXEC uspErrorHandling;        
END CATCH;        
SET NOCOUNT OFF;        
END

GO

