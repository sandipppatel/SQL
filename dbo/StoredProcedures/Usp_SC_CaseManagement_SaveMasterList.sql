
          
CREATE PROCEDURE [Usp_SC_CaseManagement_SaveMasterList]      
-- ================================================================================================                        
-- Author  : Haresh Kyada                        
-- Created on :                         
-- Description : Save Master List                   
-- Parameters :   
/*  
DECLARE @dtRequestTypeTxn TT_SC_GenericTypeTxn;  
INSERT INTO @dtRequestTypeTxn (ID) VALUES (1818)  
EXEC [Usp_SC_CaseManagement_SaveMasterList]     
@CompanyID = 1,  
 @ClientID =20,          
 @ID = 0,          
 @Value ='Inhouse',          
 @SortOrder =10,          
 @IsActive = 1,          
 @CreatedBy =1341,          
 @For ='Company',          
 @EntryTypeID =1,          
 @Code =null,          
 @IsDefaultSelected  = 0          
 ,@SubCode =null         
 ,@DisplayName =null         
 ,@ParentMasterListID  =NULL   
 ,@CaseManagementTicketCategoryMasterID =null  
 ,@dtRequestTypeTxn=@dtRequestTypeTxn    
  
*/  
                      
-- Update History :-                      
 -- Updated By: Hrishikesh Nangare                      
 -- Updated On: 26/11/2024                       
 -- Description: Added parameter @CompanyID - For company wise ticketing system       
-- =================================================================================================     
 @CompanyID TINYINT = 0,  
 @ClientID INT,          
 @ID INT = 0,          
 @Value varchar(100),          
 @SortOrder int,          
 @IsActive bit,          
 @CreatedBy int,          
 @For varchar(50),          
 @EntryTypeID int=null,          
 @Code varchar(20)='',          
 @IsDefaultSelected bit = NULL          
 ,@SubCode varchar(100)=''          
 ,@DisplayName varchar(250)=''          
 ,@ParentMasterListID INT =NULL   
 ,@CaseManagementTicketCategoryMasterID INT=NULL  
 ,@dtRequestTypeTxn TT_SC_GenericTypeTxn READONLY   
AS          
BEGIN     
		BEGIN TRAN          
		BEGIN TRY          
			-- SET NOCOUNT ON added to prevent extra result sets from          
			-- interfering with SELECT statements.          
			SET NOCOUNT ON;          
			IF(@ParentMasterListID=0)        
			BEGIN        
				SET @ParentMasterListID=NULL        
			END 
			
			IF(@ID = 0)          
			BEGIN     
				INSERT INTO CaseManagementMasterList         
					([Name]          
					,[Value]          
					,[SortOrder]          
					,IsActive          
					,[CreatedBy]          
					,[CreatedOn]          
					,[EntryTypeID]          
					,[ClientID]          
					,Code          
					,IsDefaultSelected          
					,SubCode          
					,DisplayName        
					,ParentMasterListID  
					,CaseManagementTicketCategoryMasterID  
					,CompanyID  
					)          
				VALUES          
					(@For          
					,@Value          
					,@SortOrder          
					,@IsActive          
					,@CreatedBy          
					,GETDATE()          
					,@EntryTypeID          
					,@ClientID          
					,@Code          
					,@IsDefaultSelected          
					,@SubCode          
					,@DisplayName        
					,@ParentMasterListID  
					,@CaseManagementTicketCategoryMasterID  
					,@CompanyID  
					)          

				SET @ID = CAST(@@IDENTITY AS INT)   
				--SET @ID = SCOPE_IDENTITY();          
			END          
			ELSE          
			BEGIN          
				UPDATE [CaseManagementMasterList]          
					SET [Value] = @Value          
					,[SortOrder] = @SortOrder          
					,[IsActive] = @IsActive          
					,[UpdatedBy] = @CreatedBy          
					,[UpdatedOn] = GETDATE()          
					,[EntryTypeID] = @EntryTypeID          
					,Code = @Code          
					,IsDefaultSelected = @IsDefaultSelected          
					,SubCode=@SubCode          
					,DisplayName=@DisplayName          
					,ParentMasterListID=@ParentMasterListID  
					,CaseManagementTicketCategoryMasterID=@CaseManagementTicketCategoryMasterID  
				WHERE MasterListID = @ID AND [Name] = @For  
			END          
      
			DELETE FROM CaseManagementMasterListRequestTypeTxn WHERE MasterListID = @ID   
			AND RequestTypeID NOT IN(SELECT ID FROM @dtRequestTypeTxn)    
    
			INSERT INTO CaseManagementMasterListRequestTypeTxn(MasterListID,RequestTypeID, CompanyID)    
			SELECT @ID,ID, @CompanyID FROM @dtRequestTypeTxn WHERE ID NOT IN(select RequestTypeID    
			FROM CaseManagementMasterListRequestTypeTxn WHERE  MasterListID = @ID) 

			SELECT @ID  

			COMMIT TRAN          
          
		END TRY          
		BEGIN CATCH          
			ROLLBACK TRAN          
			EXEC uspErrorHandling     
		END CATCH                  
END

GO

