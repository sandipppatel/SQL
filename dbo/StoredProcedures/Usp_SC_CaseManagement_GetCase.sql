CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_GetCase]  
-- ================================================================================================              
-- Author  : Haresh Kyada              
-- Created on :               
-- Description : Get Case By Request ID            
-- Parameters : EXEC [Usp_SC_CaseManagement_GetCase] @RequestID=2778 
            
-- Update History :-            
 -- Updated By: Hrishikesh Nangare            
 -- Updated On: 22/05/2024             
 -- Description: change parameter name @ID to @RequestID. Added IF condition    
   
 -- Updated By: Hrishikesh Nangare            
 -- Updated On: 15/07/2024             
 -- Description: remove DESC Keyword for selecting Note  
  
 -- Updated By: Hrishikesh Nangare            
 -- Updated On: 02/08/2024             
 -- Description: update select statement for note  
         
 -- Updated By: Hrishikesh Nangare          
 -- Updated On: 3/12/2024           
 -- Description: added parameter @CompanyID - For company wise ticketing system.     

 -- Updated By: Hrishikesh Nangare          
 -- Updated On: 16/4/2025         
 -- Description: added CTE RankedNotes for getting Note.

 -- Updated By: Hrishikesh Nangare          
 -- Updated On: 6/5/2025         
 -- Description: remove CTE RankedNotes. Added CTE NotesWithRowNumber for getting Notes.

 -- Updated By: Hrishikesh Nangare          
 -- Updated On: 4/6/2025         
 -- Description: added @IsAccepted and @IsForwarded parameters in the select statement.

 -- Updated By: Hrishikesh Nangare          
 -- Updated On: 28/6/2025         
 -- Description: added @IsRejected parameters in the select statement.
-- =================================================================================================       
@CompanyID TINYINT = 0,
@RequestID INT = 0      
AS      
BEGIN      
	BEGIN TRY      
		SET NOCOUNT ON;      
		IF(@RequestID > 0)      
		BEGIN      
			DECLARE @IsAccepted BIT = 0;
			DECLARE @IsForwarded BIT = 0;
			DECLARE @IsRejected BIT = 0;

			IF EXISTS (
				SELECT 1
				FROM CaseManagementAcceptRequestUserTxn WITH (NOLOCK)
				WHERE RequestID = @RequestID
			)
			BEGIN
				SET @IsAccepted = 1;
			END

			IF EXISTS (
				SELECT 1
				FROM CaseManagementRequestForward WITH (NOLOCK)
				WHERE RequestID = @RequestID
			)
			BEGIN
				SET @IsForwarded = 1;
			END

			IF EXISTS (
				SELECT 1
				FROM CaseManagementRequestReject WITH (NOLOCK)
				WHERE RequestID = @RequestID
			)
			BEGIN
				SET @IsRejected = 1;
			END

			SELECT  
				CMR.RequestID  
				,CMR.RequestTypeID  
				,CMR.EntityID  
				,CMR.PriorityID  
				,CMR.StatusID  
				,CMR.CreatedBy  
				,CMR.CreatedOn  
				,CMR.UpdatedBy  
				,CMR.UpdatedOn  
				,CMR.OwnerShipID  
				,CMR.CC  
				,CMR.DueDate  
				,CMR.CandidateID  
				,CMR.AssignedTo AS AssignedToIDs 
				,CMR.AcceptedBy  
				,CMR.AcceptedOn  
				,CMR.CandidateName  
				,CMR.CreatedByName  
				,CMR.OwnerShipName  
				,CMR.AssignedToName  
				,CMR.UpdateByName  
				,CMR.RejectedBy  
				,CMR.RejectedOn  
				,CMR.RequestFrom,  
				CMRT.Name AS RequestTypeName,  
				EN.EntityName,  
				(SELECT TOP 1 ParentMasterListID From CaseManagementMasterList WITH(NOLOCK)     
				LEFT JOIN [CaseManagementRequest] CR1 WITH(NOLOCK)       
				ON CaseManagementMasterList.ParentMasterListID = CR1.EntityID    
				WHERE CaseManagementMasterList.MasterListID = CMR.StatusID) AS StagesID,  
				CC.CaseManagementTicketCategoryMasterID AS CategoryID,  
				CC.ClientID,  
				CMR.CreatedBy AS OwnerShipID,
				@IsAccepted AS IsAccepted,
				@IsForwarded AS IsForwarded,
				@IsRejected AS IsRejected
			FROM CaseManagementRequest CMR WITH(NOLOCK)  
			INNER JOIN CaseManagementRequestType CMRT WITH(NOLOCK)   
			ON CMRT.RequestTypeID = CMR.RequestTypeID  
			LEFT JOIN   
			(SELECT MasterListID, [Value] AS EntityName FROM CaseManagementMasterList WITH(NOLOCK)) EN   
			ON EN.MasterListID = CMR.EntityID  
			LEFT JOIN   
			(SELECT   
			CMM2.MasterListID,   
			CTC.CaseManagementTicketCategoryMasterID,  
			CTC.ClientID  
			FROM CaseManagementTicketCategoryMaster CTC WITH(NOLOCK)  
			JOIN CaseManagementMasterList CMM2 WITH(NOLOCK)   
			ON CMM2.CaseManagementTicketCategoryMasterID = CTC.CaseManagementTicketCategoryMasterID) CC   
			ON CC.MasterListID = CMR.EntityID  
			WHERE CMR.RequestID = @RequestID 
			
			;WITH NotesWithRowNumber AS (
				SELECT 
					rn.NoteID,
					rn.RequestID,
					rn.Note,
					rn.CreatedByID,
					rn.CreatedOn,
					um.DisplayUserName AS CreatedByName,
					ROW_NUMBER() OVER (ORDER BY rn.CreatedOn) AS RowNum,
					COUNT(*) OVER () AS TotalCount
				FROM CaseManagementRequestNote rn WITH(NOLOCK)
				INNER JOIN UserMaster um ON um.UserID = rn.CreatedByID
				WHERE rn.RequestID = @RequestID
				AND rn.NoteType IS NOT NULL
			)
			SELECT NoteID, RequestID, Note, CreatedByID, CreatedOn, CreatedByName
			FROM NotesWithRowNumber
			ORDER BY CreatedOn DESC
			--WHERE 
			--	(TotalCount = 1 AND RowNum <> 1)
			--	OR (TotalCount > 1 AND RowNum <> 2);
		END      
	END TRY      
	BEGIN CATCH      
		EXEC uspErrorHandling      
	END CATCH      
END

GO

