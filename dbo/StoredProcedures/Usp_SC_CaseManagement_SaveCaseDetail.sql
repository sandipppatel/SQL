
  
CREATE PROCEDURE [Usp_SC_CaseManagement_SaveCaseDetail]  
-- ================================================================================================          
-- Author  : Haresh Kyada          
-- Created on :           
-- Description : Save Case Detail      
-- Parameters : EXEC [Usp_SC_CaseManagement_SaveCaseDetail] @RequestID=2535,  @Key=1546, @Value='Allen', @CreatedBy=1081, @File= ''   
        
-- Update History :-        
 -- Updated By:         
 -- Updated On:         
 -- Description:        
-- =================================================================================================  
@RequestID INT,  
@Key INT,   
@Value NVARCHAR(MAX),   
@CreatedBy INT,  
@File VARBINARY(MAX)= null  
AS  
BEGIN  
		BEGIN TRAN  
		BEGIN TRY  
			SET NOCOUNT ON;  
				DECLARE @ID INT  
				IF NOT EXISTS(SELECT * FROM [CaseManagementRequestDetail] WITH(NOLOCK) 
					WHERE [CaseManagementRequestDetail].RequestID = @RequestID 
					AND [CaseManagementRequestDetail].[Key] = @Key)  
				BEGIN  
					INSERT INTO [CaseManagementRequestDetail] (RequestID, [Key], [Value], CreatedBy, CreatedOn)  
					VALUES (@RequestID, @Key, @Value, @CreatedBy, GETDATE())      
  
					SET @ID = @@IDENTITY 
					
					IF @RequestID>0 AND EXISTS(select 1 from CaseManagementRequestTypeControl WITH(NOLOCK) where RequestTypeControlID=@Key AND Label='Message')  
					BEGIN  
						INSERT INTO CaseManagementRequestNote(RequestID,Note,CreatedByID,CreatedOn)  
						VALUES(@RequestID,@Value,@CreatedBy,GETDATE())       
					END  
				END  
				ELSE  
				BEGIN  
					UPDATE [CaseManagementRequestDetail] SET   
					[Value] = @Value,   
					UpdatedBy = @CreatedBy,   
					UpdatedOn = GETDATE()  
					WHERE RequestID = @RequestID   
					AND [Key] = @Key  
					SELECT @ID = RequestDetailID FROM [CaseManagementRequestDetail] WITH(NOLOCK) 
					WHERE [CaseManagementRequestDetail].RequestID = @RequestID 
					AND [CaseManagementRequestDetail].[Key] = @Key  
				END  
  
			--INSERT FILE  
				IF (@File IS NOT NULL)  
				BEGIN  
					INSERT INTO [CaseManagementRequestDetailFile] (RequestDetailID, [File], [FileName], UploadedBy, UploadDate) 
					VALUES (@ID, @File, @Value, @CreatedBy, GETDATE())  
				END  
  
				COMMIT TRAN  
  
				SELECT @ID   
		END TRY  
		BEGIN CATCH  
			ROLLBACK TRAN  
			EXEC uspErrorHandling  
		END CATCH    
END

GO

