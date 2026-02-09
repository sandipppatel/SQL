      
      
CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_CP_SaveCase]                          
-- ================================================================================================                                  
-- Author  : Hrishikesh Nangare                                  
-- Created on : 27/06/2024                               
-- Description : Save Case                               
-- Parameters : EXEC [Usp_SC_CaseManagement_CP_SaveCase] 0, 240, 1191,11,4,'Saurabh', 'Bhansali', 'saurabh_19jun25@yopmail.com', 'TalentArbor'                            
                                
-- Update History :-                                
-- Suchit 07032025 @StatusText condition added    

-- Updated By: Hrishikesh Nangare          
 -- Updated On: 16/4/2025         
 -- Description: added CaseManagementTicketCategoryMasterID filter for getting @PriorityID.

 -- Updated By: Hrishikesh Nangare          
 -- Updated On: 19/6/2025         
 -- Description: added @RequestFrom condition for -  OwnerShipName data insertion. 
 --				added DisplayUserName for @AssignedToName select statement.
-- =================================================================================================                           
@RequestID INT = 0,         
@EntityID INT,           
@RequestTypeID INT,         
@TenantMasterID INT,        
@ClientID INT,        
@FirstName AS NVARCHAR(250), 
@LastName AS NVARCHAR(250),        
@Email AS NVARCHAR(250),        
@RequestFrom NVARCHAR(250)                      
                    
AS                          
BEGIN                          
	BEGIN TRAN                          
	BEGIN TRY        
		SET NOCOUNT ON;    
		DECLARE @CategoryName NVARCHAR(10) = 'General';        
		DECLARE @CategoryID INT = 0;        
		DECLARE @PriorityText NVARCHAR(10) = 'High';        
		DECLARE @PriorityID INT = 0;        
		DECLARE @StagesID INT = 0;        
		DECLARE @StagesText NVARCHAR(100) = 'Recognize Request';        
		DECLARE @StatusID INT= 0;        
		DECLARE @StatusText NVARCHAR(100) = 'New';        
		DECLARE @CreatedByID INT= 55;        
		DECLARE @OwnerShipID INT = 0;        
		DECLARE @CC NVARCHAR(100) = NULL;        
		DECLARE @DueDate DATETIME = NULL;        
		DECLARE @CandidateID INT = 0;        
		DECLARE @Note NVARCHAR(MAX) = NULL;        
		DECLARE @AssignedTo VARCHAR(MAX) = NULL;        
		DECLARE @CandidateName NVARCHAR(250) =NULL;        
		DECLARE @OwnerShipName NVARCHAR(250) = NULL;        
		DECLARE @DisplayUserName NVARCHAR(250) = NULL;        
		DECLARE @UserEmail NVARCHAR(250) = NULL;        
		DECLARE @CreatedByName NVARCHAR(250) = NULL;        
		DECLARE @AssignedToName NVARCHAR(MAX) = NULL;        
        
		SELECT @CategoryID=CaseManagementTicketCategoryMasterID       
		FROM CaseManagementMasterList WITH(NOLOCK)       
		WHERE MasterListID=@EntityID      
		AND ClientID = @ClientID;       
      
		--SELECT @CategoryID = CaseManagementTicketCategoryMasterID       
		-- FROM CaseManagementTicketCategoryMaster WITH(NOLOCK)       
		-- WHERE CategoryName = @CategoryName        
		-- AND ClientID = @ClientID;         
      
		SELECT @PriorityID = MasterListID       
		FROM CaseManagementMasterList WITH(NOLOCK)       
		WHERE Name = 'Priority'      
		AND  Value = @PriorityText       
		AND ClientID = @ClientID
		AND CaseManagementTicketCategoryMasterID=@CategoryID;  
         
		SELECT @StagesID = MasterListID       
		FROM CaseManagementMasterList WITH(NOLOCK)       
		WHERE Name = 'Stages'       
		AND  Value = @StagesText       
		AND CaseManagementTicketCategoryMasterID = @CategoryID        
		AND ClientID=@ClientID      
      
		SELECT @StatusID = MasterListID       
		FROM CaseManagementMasterList       
		WHERE ParentMasterListID=@StagesID 
		AND Value = @StatusText     
		AND ClientID=@ClientID AND SortOrder=1      
         
		SELECT @AssignedTo = AssignedTo       
		FROM CaseManagementRequestType WITH(NOLOCK)       
		WHERE RequestTypeID = @RequestTypeID        
		AND ClientID=@ClientID      
         
		SELECT @DisplayUserName = DisplayUserName       
		FROM UserMaster WITH(NOLOCK) WHERE UserID= @OwnerShipID        
         
		SELECT @UserEmail =  UserEmail       
		FROM UserMaster WITH(NOLOCK) WHERE UserID= @OwnerShipID        
        
		IF(@RequestFrom='TalentArbor')
		BEGIN
			SELECT @OwnerShipName = 
				ISNULL(@FirstName, '') + ' ' + 
				ISNULL(@LastName, '') + ' (' + 
				ISNULL(@Email, '') + ')';
		END
		ELSE
		BEGIN
			SELECT @OwnerShipName = @DisplayUserName + '('+@UserEmail+')'; 
		END      
         
		SELECT @CreatedByName = @FirstName + ' ' + @LastName;         
       
		IF(LEN(@AssignedTo)>0)      
		BEGIN      
			SELECT @AssignedToName = STUFF((
				SELECT ', ' + DisplayUserName + ' (' + UserEmail + ')'
				FROM UserMaster WITH(NOLOCK)
				WHERE UserID IN (SELECT Data FROM dbo.Split(@AssignedTo, ','))
				FOR XML PATH(''), TYPE
			).value('.', 'NVARCHAR(MAX)'), 1, 2, '')       
		END    
        
		IF(@RequestID = 0)         
		BEGIN                          
			INSERT INTO [CaseManagementRequest]                          
				(RequestTypeID,         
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
				RequestFrom)                          
			VALUES                          
				(@RequestTypeID,        
				@EntityID,         
				@PriorityID,        
				@StatusID,         
				@CreatedByID,         
				GETDATE(),         
				@OwnerShipID,         
				@CC,         
				@DueDate,         
				@CandidateID,        
				@AssignedTo,                      
				@CandidateName,         
				@CreatedByName,         
				@OwnerShipName,         
				@AssignedToName,         
				@RequestFrom)                          
                 
			SET @RequestID = @@IDENTITY                   
                             
			INSERT INTO [CaseManagementRequestStatusHistory] (RequestID, StatusID, CreatedBy, CreatedOn)                           
			VALUES (@RequestID, @StatusID, @CreatedByID, GETDATE())                          
		END                          
         
		--ELSE                          
		--BEGIN                          
		-- DECLARE @ExistingStatusID INT                          
		-- SELECT @ExistingStatusID = StatusID FROM [CaseManagementRequest] WHERE [RequestID] = @RequestID                          
                          
		-- --UPDATE [CaseManagementRequest] SET                           
		-- --RequestTypeID = @RequestTypeID,                           
		-- --EntityID = @EntityID,                           
		-- --PriorityID = @PriorityID,                           
		-- --StatusID = @StatusID,                           
		-- --UpdatedBy = @CreatedByID,                           
		-- --UpdatedOn = GETDATE(),                          
		-- --OwnerShipID = @OwnerShipID,                           
		-- --CC = @CC ,                           
		-- --DueDate = @DueDate ,                           
		-- --CandidateID = @CandidateID ,                          
		-- --CandidateName = @CandidateName,                          
		-- --AssignedTo =@AssignedTo ,                          
		-- --UpdateByName = @CreatedByName,                           
		-- --OwnerShipName = @OwnerShipName,                           
		-- --AssignedToName = @AssignedToName                          
		-- --WHERE [RequestID] = @RequestID                          
                          
		-- IF (@ExistingStatusID <> @StatusID)                          
		-- BEGIN                          
		--  INSERT INTO [CaseManagementRequestStatusHistory] (RequestID, StatusID, CreatedBy, CreatedOn)                           
		--  VALUES (@RequestID, @StatusID, @CreatedByID, GETDATE())                          
		-- END                          
		--END                          
                          
		IF (@Note IS NOT NULL AND LEN(@Note) >0)                    
		BEGIN                          
			INSERT INTO [CaseManagementRequestNote] (RequestID, Note, CreatedByID)                          
			VALUES (@RequestID, @Note, @CreatedByID)                         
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

