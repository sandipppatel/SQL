
CREATE PROCEDURE [Beta_usp_Get_Client_EmailFolder]

/*
Author		: Haresh Kyada
Created On  : 03/22/2022
Description : Get the all client email folder based on onboarding configuration
*/

AS
     BEGIN
        BEGIN TRY
			SELECT FM.EmailFolderID,
				EmailFolderName
				FROM EmailFolderMaster FM WITH (NOLOCK)
				WHERE FM.EmailFolderID IN(43,47)
				AND FM.CompanyID = 1	
			UNION  ALL
				SELECT CCT.FromEmailID as EmailFolderID,CM.ClientNAme from ClientFromemailTxn CCT WITH(NOLOCK) 
				INNER JOIN ClientMaster CM WITH(NOLOCK)
				ON CM.ClientID=CCT.ClientID
		END TRY
        BEGIN CATCH
            EXEC uspErrorHandling;
        END CATCH;
     END;

GO

