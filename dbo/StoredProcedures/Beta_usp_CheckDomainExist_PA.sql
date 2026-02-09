  
CREATE PROCEDURE  [dbo].[Beta_usp_CheckDomainExist_PA]  
    /*  
Author      : Vinay Krishna  
Created On  : March 1st 2025  
Modified On : [Current Date]  
Description : Checks if a domain exists in ClientContactTxn or ClientMaster tables  
Parameters  : EXEC [dbo].[Beta_usp_CheckDomainExist_PA] 'microsoft.com'  
*/  
    @Domain NVARCHAR(200)  
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  
  
        DECLARE @Exists BIT = 0;  
  
        IF EXISTS (  
            SELECT 1 FROM (  
                SELECT RIGHT(CCT.Email, LEN(CCT.Email) - CHARINDEX('@', CCT.Email)) AS Domain  
                FROM ClientContactTxn CCT WITH (NOLOCK)  
                INNER JOIN ClientMaster CM WITH (NOLOCK)   
                    ON CM.ClientID = CCT.ClientID  
                WHERE CCT.CompanyID = 1    
                    AND CCT.IsActive = 1   
                    AND CM.IsActive = 1  
                    AND RIGHT(CCT.Email, LEN(CCT.Email) - CHARINDEX('@', CCT.Email)) = @Domain  
                  
                UNION ALL  
                  
                SELECT RIGHT(Email, LEN(Email) - CHARINDEX('@', Email)) AS Domain   
                FROM ClientMaster WITH (NOLOCK)  
                WHERE IsActive = 1  
                    AND RIGHT(Email, LEN(Email) - CHARINDEX('@', Email)) = @Domain  
            ) AS CombinedResults  
            WHERE Domain = @Domain  
                AND Domain IS NOT NULL   
                AND Domain <> ''  
        )  
        SET @Exists = 1;  
  
        SELECT @Exists AS DomainExists;  
  
        SET NOCOUNT OFF;  
    END TRY  
  
    BEGIN CATCH  
        EXEC uspErrorHandling;  
    END CATCH;  
END

GO

