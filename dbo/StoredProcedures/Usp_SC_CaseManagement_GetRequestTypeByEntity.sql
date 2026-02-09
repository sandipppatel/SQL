CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_GetRequestTypeByEntity]     
-- ============================================================================================          
-- Author  : Haresh Kyada          
-- Created on :           
-- Description : Get Request Type By Entity          
-- Parameters : EXEC [Usp_SC_CaseManagement_GetRequestTypeByEntity] @EntityID=240, @ClientID=4        
        
-- Update History :-        
 -- Updated By: Hrishikesh Nangare        
 -- Updated On: 15/05/2024         
 -- Description: added CAST for RequestTypeID    
   
 -- Update History :-                        
 -- Updated By: Hrishikesh Nangare                        
 -- Updated On: 2/12/2024                         
 -- Description: Added parameter @CompanyID - For company wise ticketing system  
 
 -- Updated By: Hrishikesh Nangare                        
 -- Updated On: 19/06/2025                        
 -- Description: added ids and emails into the select statement.  
-- ==============================================================================================        
 @CompanyID TINYINT=0  
 ,@EntityID INT = 0      
 ,@ClientID INT = 0    
AS          
BEGIN          
	BEGIN TRY          
		SET NOCOUNT ON;      

		SELECT           
			CAST(RequestTypeID AS NVARCHAR(10)) AS value,          
			[Name] as text,
			AssignedTo as ids,
			(
				SELECT STRING_AGG(CONCAT(UM.DisplayUserName, ' (', UM.UserEmail, ')'), ', ')
				FROM STRING_SPLIT(ISNULL(RT.AssignedTo, ''), ',') AS s
				INNER JOIN UserMaster UM ON TRY_CAST(s.value AS INT) = UM.UserID
			) AS emails
		FROM CaseManagementRequestType RT WITH(NOLOCK)          
		WHERE EntityID = @EntityID       
		AND IsActive=1       
		AND ClientID=@ClientID   
		--AND CompanyID=@CompanyID  
	END TRY          
	BEGIN CATCH          
		EXEC uspErrorHandling          
	END CATCH          
END

GO

