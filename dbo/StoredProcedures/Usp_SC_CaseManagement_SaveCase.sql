CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_SaveCase]   
-- ================================================================================================                        
-- Author  : Haresh Kyada                        
-- Created on :                         
-- Description : Save Case                     
-- Parameters : EXEC [Usp_SC_CaseManagement_SaveCase]                  
                      
-- Update History :-                      
 -- Updated By: Hrishikesh Nangare                      
 -- Updated On: 22/05/2024                       
 -- Description: Change parameter name @ID to @RequestID     
   
 -- Updated By: Hrishikesh Nangare                      
 -- Updated On: 22/11/2024                       
 -- Description: Added parameter @CompanyID - For company wise ticketing system    
  
 -- Updated By: Hrishikesh Nangare                      
 -- Updated On: 09/06/2025                       
 -- Description: Added parameter @NoteTypeID. Update insert statement for CaseManagementRequestNote table.  

 -- Updated By: Vaibhavi Raval
 -- Updated On: 26 Sept 2025                      
 -- Description: Change datatype of companyID parameter to INT from TINYINT and added with(nolock) in select statement
-- =================================================================================================                 
 @ClientID INT,  
 @RequestID INT = 0,                
 @CategoryID INT,                
 @RequestTypeID INT,                
 @EntityID INT,                
 @PriorityID INT,                
 @StagesID INT,                
 @StatusID INT,                
 @CreatedByID INT,                
 @OwnerShipID INT,                
 @CC NVARCHAR(100),                
 @DueDate DATETIME,                
 @CandidateID INT,   
 @NoteTypeID NVARCHAR(max),   
 @Note NVARCHAR(max),                
 @AssignedToIDs VARCHAR(max),                
 @CandidateName NVARCHAR(250),                
 @OwnerShipName NVARCHAR(250),                
 @CreatedByName NVARCHAR(250),                
 @AssignedToName NVARCHAR(max),               
 @RequestFrom NVARCHAR(250),  
 @CompanyID INT   
AS                
BEGIN                
  BEGIN TRAN                
  BEGIN TRY                
  SET NOCOUNT ON;              
                
    IF(@RequestID = 0)                
    BEGIN     
     DECLARE @UserTypeText VARCHAR(100);  
     DECLARE @UserTypeID TINYINT;  
  
     SELECT @UserTypeText = Value FROM CaseManagementMasterList WITH(NOLOCK)   
     WHERE MasterListID= @EntityID AND CaseManagementTicketCategoryMasterID = @CategoryID;  
          
     IF EXISTS (SELECT 1 FROM UserTypeMaster WITH(NOLOCK) WHERE UserTypeText = @UserTypeText)  
     BEGIN  
      SELECT @UserTypeID = UserTypeID   
      FROM UserTypeMaster WITH(NOLOCK)  
      WHERE UserTypeText = @UserTypeText;  
     END  
     ELSE  
     BEGIN  
      SET @UserTypeID = 0;  
     END  
  
     INSERT INTO [CaseManagementRequest]                
     (        
      RequestTypeID,   
      EntityID,   
      PriorityID,   
      StatusID,   
      CreatedBy,   
      CreatedOn,   
      OwnerShipID,   
      CC,   
      DueDate,   
      CandidateID,   
      AssignedTo,             
      CandidateName,   
      CreatedByName,   
      OwnerShipName,   
      AssignedToName,   
      RequestFrom,  
      CompanyID  
     )                
     VALUES                
     (        
      @RequestTypeID,   
      @EntityID,   
      @PriorityID,   
      @StatusID,  
      @CreatedByID,   
      GETDATE(),   
      @OwnerShipID,   
      @CC,   
      @DueDate,   
      @CandidateID,   
      @AssignedToIDs,            
      @CandidateName,   
      @CreatedByName,   
      @OwnerShipName,   
      @AssignedToName,   
      @RequestFrom,  
      @CompanyID  
     )                
       
     SET @RequestID = @@IDENTITY         
                   
     INSERT INTO [CaseManagementRequestStatusHistory]   
     (  
      RequestID,   
      StatusID,   
      CreatedBy,   
      CreatedOn  
     )                 
     VALUES   
     (  
      @RequestID,   
      @StatusID,   
      @CreatedByID,   
      GETDATE()  
     )      
       
     IF(@CandidateID > 0)  
     BEGIN  
      INSERT INTO CaseManagementRequestCandidateTxn  
      (  
       DataID,  
       RequestID,  
       UserTypeID,  
       CompanyID  
      )  
      VALUES   
      (  
       @CandidateID,  
       @RequestID,  
       @UserTypeID,  
       @CompanyID  
      )  
     END  
    END                
    ELSE                
    BEGIN                
     DECLARE @ExistingStatusID INT                
     SELECT @ExistingStatusID = StatusID FROM [CaseManagementRequest] WITH(NOLOCK) WHERE [RequestID] = @RequestID                
                
     UPDATE [CaseManagementRequest] SET                 
     RequestTypeID = @RequestTypeID,                 
     EntityID = @EntityID,                 
     PriorityID = @PriorityID,                 
     StatusID = @StatusID,                 
     UpdatedBy = @CreatedByID,                 
     UpdatedOn = GETDATE(),                
     OwnerShipID = @OwnerShipID,                 
     CC = @CC ,                 
     DueDate = @DueDate ,                 
     CandidateID = @CandidateID ,                
     CandidateName = @CandidateName,                
     AssignedTo =@AssignedToIDs,                
     UpdateByName = @CreatedByName,                 
     OwnerShipName = @OwnerShipName,                 
     AssignedToName = @AssignedToName                
     WHERE [RequestID] = @RequestID                
                
     IF (@ExistingStatusID <> @StatusID)                
     BEGIN                
      INSERT INTO [CaseManagementRequestStatusHistory] (RequestID, StatusID, CreatedBy, CreatedOn)                 
      VALUES (@RequestID, @StatusID, @CreatedByID, GETDATE())                
     END                
    END                
                
    IF (@Note IS NOT NULL AND LEN(@Note) >0)                
    BEGIN                
     INSERT INTO [CaseManagementRequestNote] (RequestID, Note, CreatedByID, NoteType)                
     VALUES (@RequestID, @Note, @CreatedByID, @NoteTypeID)               
    END                    
          
    COMMIT TRAN           
    SELECT @RequestID AS RequestID    
  END TRY                
  BEGIN CATCH                
   ROLLBACK TRAN                
   EXEC uspErrorHandling                  
  END CATCH              
END

GO

