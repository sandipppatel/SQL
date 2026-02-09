CREATE PROCEDURE [Beta_Usp_GetAllJobTypeListSearchFilter]  
-- =============================================  
-- Author:  Bhavesh Rabari  
-- Create date: 10 September 2021  
-- Description: get all job type list for search filter  
-- EXEC [Beta_Usp_GetAllJobTypeListSearchFilter]   
-- =============================================  
-- Add the parameters for the stored procedure here   
---------------------------------------------------
--S.NO			Name			Date				Desc
--1			Srishti Gaur	22/10/2024		CABID:10895 Commented temporaryremote 
---------------------------------------------------
AS  
     BEGIN  
         -- SET NOCOUNT ON added to prevent extra result sets from  
         -- interfering with SELECT statements.  
         SET NOCOUNT ON;  
          
           
         BEGIN TRY  
    --         SELECT  1 as JobTypeID,  
    --'temporaryremote' as JobTypeName,  
    --'Temporary Remote' as JobTypeDisplayName,  
    --2 as SortingID  
    --union   
    select 1 as JobTypeID,  
    'locationindependent' as JobTypeName,  
    'Location Independent' as JobTypeDisplayName,  
      
    1 as SortingID  
    union  
    SELECT  2 as JobTypeID,  
    'all' as JobTypeName,  
    'All' as JobTypeDisplayName,  
    2 as SortingID  
    order by SortingID  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
         SET NOCOUNT OFF;  
     END;

GO

