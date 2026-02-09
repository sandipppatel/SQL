
CREATE PROCEDURE [Usp_SC_GetAll_Client_JobCollection]     
-- ==================================================================================================    
-- Author:  Vishakha Thorave    
-- Create date: 22 jan 2022    
-- Description: Get All Client List from JobCollection     
-- Parameters: Exec Usp_SC_GetAll_Client_JobCollection '','',0    
-- ==================================================================================================    
-- Add the parameters for the stored procedure here    
@SearchString VARCHAR(100) = NULL,    
@Source       VARCHAR(30)  = NULL,    
@Limit        INT          = 0    
AS    
 BEGIN    
  -- SET NOCOUNT ON added to prevent extra result sets from    
  -- interfering with SELECT statements.    
  SET NOCOUNT ON;    
  BEGIN TRY    
   DECLARE @PageNo INT= 1;    
   DECLARE @firstRecord INT;    
   SET @firstRecord = (@PageNo - 1) * @Limit;    
   IF @Source IS NOT NULL    
    AND @Source <> ''    
    BEGIN    
     IF @Source = 'Direct Employer'    
      BEGIN    
       IF @Limit > 0    
        BEGIN    
         SELECT CM.ClientID As JobScrapingCompanyID,    
          CM.ClientName AS Client    
         FROM JobScrapingCompany JSC WITH (NOLOCK)  
   INNER JOIN ClientMaptoScrapingCompany CMSC WITH (NOLOCK) on JSC.JobScrapingCompanyID = CMSC.JobScrapingCompanyID   
   INNER JOIN ClientMaster CM WITH (NOLOCK) on CMSC.ClientID = CM.ClientID  
         WHERE CM.IsActive = 1    
          AND ((@SearchString IS NOT NULL    
            AND @SearchString <> ''    
            AND Company like '%' + @SearchString + '%')    
           OR ((@SearchString IS NULL    
             OR @SearchString = '')    
            AND 1 = 1))    
         ORDER BY Client ASC    
         OFFSET @firstRecord ROWS FETCH NEXT @Limit ROWS ONLY    
         OPTION(RECOMPILE);    
        END;    
       ELSE    
        BEGIN    
         SELECT CM.ClientID As JobScrapingCompanyID,    
          CM.ClientName AS Client     
         FROM JobScrapingCompany JSC WITH (NOLOCK)  
   INNER JOIN ClientMaptoScrapingCompany CMSC WITH (NOLOCK) on JSC.JobScrapingCompanyID = CMSC.JobScrapingCompanyID   
   INNER JOIN ClientMaster CM WITH (NOLOCK) on CMSC.ClientID = CM.ClientID    
         WHERE CM.IsActive = 1    
          AND ((@SearchString IS NOT NULL    
            AND @SearchString <> ''    
            AND Company like '%' + @SearchString + '%')    
           OR ((@SearchString IS NULL    
             OR @SearchString = '')    
            AND 1 = 1))    
         ORDER BY Client ASC;    
        END;    
      END;    
     ELSE    
     IF @Source = 'SourcePros'    
      BEGIN    
       IF @Limit > 0    
        BEGIN    
         SELECT ClientID AS JobScrapingCompanyID,    
          ClientName AS Client    
         FROM ClientMaster CM WITH (NOLOCK)    
         WHERE --CompanyID = 1  AND   
    IsActive = 1    
          AND ((@SearchString IS NOT NULL    
            AND @SearchString <> ''    
            AND ClientName like '%' + @SearchString + '%')    
           OR ((@SearchString IS NULL    
             OR @SearchString = '')    
            AND 1 = 1))    
         ORDER BY Client    
         OFFSET @firstRecord ROWS FETCH NEXT @Limit ROWS ONLY    
         OPTION(RECOMPILE);    
        END;    
       ELSE    
        BEGIN    
         SELECT ClientID AS JobScrapingCompanyID,    
          ClientName AS Client    
         FROM ClientMaster CM WITH (NOLOCK)    
         WHERE --CompanyID = 1  AND   
   IsActive = 1    
          AND ((@SearchString IS NOT NULL    
            AND @SearchString <> ''    
            AND ClientName like '%' + @SearchString + '%')    
           OR ((@SearchString IS NULL    
             OR @SearchString = '')    
            AND 1 = 1))    
         ORDER BY Client;    
        END;    
      END;    
     ELSE    
      BEGIN    
      
 IF @Limit > 0    
        BEGIN    
  SELECT CM.ClientID As JobScrapingCompanyID,    
         CM.ClientName AS Client     
         FROM JobScrapingCompany JSC WITH (NOLOCK)  
   INNER JOIN ClientMaptoScrapingCompany CMSC WITH (NOLOCK) on JSC.JobScrapingCompanyID = CMSC.JobScrapingCompanyID   
   INNER JOIN ClientMaster CM WITH (NOLOCK) on CMSC.ClientID = CM.ClientID           
         WHERE CM.IsActive = 1    
          AND ((@SearchString IS NOT NULL    
            AND @SearchString <> ''    
            AND Company like '%' + @SearchString + '%')    
           OR ((@SearchString IS NULL    
             OR @SearchString = '')    
            AND 1 = 1))    
         ORDER BY Client ASC    
         OFFSET @firstRecord ROWS FETCH NEXT @Limit ROWS ONLY    
         OPTION(RECOMPILE);    
        END;    
       ELSE    
        BEGIN    
         SELECT CM.ClientID As JobScrapingCompanyID,    
         CM.ClientName AS Client     
         FROM JobScrapingCompany JSC WITH (NOLOCK)  
   INNER JOIN ClientMaptoScrapingCompany CMSC WITH (NOLOCK) on JSC.JobScrapingCompanyID = CMSC.JobScrapingCompanyID   
   INNER JOIN ClientMaster CM WITH (NOLOCK) on CMSC.ClientID = CM.ClientID           
         WHERE CM.IsActive = 1  
          AND ((@SearchString IS NOT NULL    
            AND @SearchString <> ''    
            AND Company like '%' + @SearchString + '%')    
           OR ((@SearchString IS NULL    
             OR @SearchString = '')    
            AND 1 = 1))    
        ORDER BY Client;    
        END;    
      END;;    
    END;    
  END TRY    
  BEGIN CATCH    
   EXEC uspErrorHandling;    
  END CATCH;    
 END;

GO

