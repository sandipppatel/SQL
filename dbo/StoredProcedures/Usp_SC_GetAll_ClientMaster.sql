
CREATE PROCEDURE [Usp_SC_GetAll_ClientMaster]

/*
Author		: Haresh Kyada
Updated NO  : 04 NOV 2022
Description : Retrive the list of client for Dropdown bind
*/

@CompanyID INT = NULL
AS
     BEGIN
         BEGIN TRY
             SELECT CM.ClientID,
                    CM.ClientName
             FROM ClientMaster CM WITH (nolock)
                  
             WHERE CM.IsActive = 1                  
             ORDER BY ClientName;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

