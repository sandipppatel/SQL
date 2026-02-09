CREATE PROCEDURE[dbo].[Usp_SC_CaseManagement_SaveTicketTemplate] 
-- ================================================================================================                                      
-- Author : Hrishikesh Nangare                                   
-- Created on : 23/08/2024                                 
-- Description : Save Ticket Templatet                                
-- Parameters : EXEC [Usp_SC_CaseManagement_SaveTicketTemplate] 0,1,2,16,4,29,0,
    
-- Update History :                                   
 -- Updated By: Hrishikesh Nangare                                 
 -- Updated On: 5/12/2024                              
 -- Description: added parameter @CompanyID - For company wise ticketing system.      
 
 -- Updated By: Hrishikesh Nangare                                 
 -- Updated On: 11/07/2025                           
 -- Description: Removed parameter @dtEmailTemplateTxn and added parameter @TenantTemplateTxnID.  
-- =================================================================================================
@CompanyID TINYINT = 0,
@ID INT = 0,
@ClientID INT,
@CategoryID INT,
@EntityID INT,
@RequestTypeID INT,
@StagesID INT,
@StatusID INT,
@IsInternalUser BIT,
@TenantTemplateTxnID INT
--@dtEmailTemplateTxn TT_SC_GenericTypeTxn READONLY  

 AS
 BEGIN    
	BEGIN TRY
        BEGIN TRAN;
        SET NOCOUNT ON;

        IF(@ID = 0)		
        BEGIN
            INSERT INTO CaseManagementMasterListEmailTemplateTxn
            (
                StatusMasterListID
                ,TenantTemplateTxnID
                ,CategoryID
                ,EntityID
                ,RequestTypeID
                ,IsInternalUser
				,StagesID
				,CompanyID
            ) 
			VALUES
			(
				@StatusID,
				@TenantTemplateTxnID,
				@CategoryID,
				@EntityID,
				@RequestTypeID,
				@IsInternalUser,
				@StagesID,
				@CompanyID
			)

    --        SELECT 
    --            @StatusID,
    --            ID,
    --            @CategoryID,
    --            @EntityID,
    --            @RequestTypeID,
    --            @IsInternalUser,
				--@StagesID,
				--@CompanyID
    --        FROM @dtEmailTemplateTxn 
    --        WHERE ID NOT IN(SELECT TenantTemplateTxnID  
				--FROM CaseManagementMasterListEmailTemplateTxn 
				--WHERE StatusMasterListID = @StatusID 
				--AND StagesID = @StagesID
				--AND EntityID = @EntityID 
				--AND RequestTypeID=@RequestTypeID)  

            SELECT CAST(@@IDENTITY AS INT); 
        END
        ELSE
        BEGIN
			UPDATE CaseManagementMasterListEmailTemplateTxn
            SET 
                StatusMasterListID = @StatusID,
				TenantTemplateTxnID = @TenantTemplateTxnID,
                CategoryID = @CategoryID,
                EntityID = @EntityID,
                RequestTypeID = @RequestTypeID,
                IsInternalUser = @IsInternalUser,
				StagesID = @StagesID,
				CompanyID = @CompanyID 
            WHERE MasterListEmailTemplateTxnID = @ID;

            SELECT @ID
        END
        COMMIT TRAN;  
	END TRY
	BEGIN CATCH
        ROLLBACK TRAN;
		EXEC uspErrorHandling
	END CATCH
 END

GO

