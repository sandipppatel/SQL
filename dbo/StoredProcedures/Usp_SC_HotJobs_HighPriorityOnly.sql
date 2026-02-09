
  
CREATE PROCEDURE [dbo].[Usp_SC_HotJobs_HighPriorityOnly]  
/*                
 Author   : Brijesh                 
 Created date : 17-June-2025  
 Modified date : 30-June-2025  
 Description  : List of Hot jobs or high priority requirements. Supports export (no paging).  
 Parameters   : EXEC [dbo].[Usp_SC_HotJobs_HighPriorityOnly]     
*/  
    @PageNo INT = 1,  
    @PageSize INT = 25,  
    @Keywords NVARCHAR(500) = '',  
    @CompanyID INT = 0,  
    @ClientID INT = 0,  
    @CountryID INT = 0,  
    @IsExport BIT = 0  -- New parameter  
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  
  
        IF @PageNo <= 0 SET @PageNo = 1;  
        DECLARE @FirstRec INT = (@PageNo - 1) * @PageSize;  
  
        ;WITH HotJobs AS  
        (  
            SELECT vh.*  
            FROM VW_HotJobsBase vh  
            WHERE  
                (@CompanyID = 0 OR vh.CompanyID = @CompanyID)  
                AND (@ClientID = 0 OR vh.ClientID = @ClientID)  
                AND (@CountryID = 0 OR vh.CountryID = @CountryID)  
                AND (  
                    @Keywords IS NULL OR @Keywords = ''  
                    OR (  
                        vh.RequirementCode LIKE '%' + @Keywords + '%'  
                        OR vh.JobTitle LIKE '%' + @Keywords + '%'  
                    )  
                ) 
								AND NOT EXISTS (
                    SELECT 1 FROM vw_TotalSubmission V WHERE V.RequirementID = vh.RequirementID
                )
        )  
  
        SELECT   
            RequirementID,  
            RequirementCode,  
            JobTitle AS JobTitleText,  
            ClientName,  
            City AS CityName,  
            StateShortName,  
            JobTypeText,  
            StatusName,  
   ClientID,  
   CreatedDate,
   RequirementDuration,
   JobTypeText,
   Skills,
            TotalCount = COUNT(1) OVER ()  
        FROM HotJobs  
        ORDER BY RequirementID DESC  
        -- Apply pagination only if not export  
        OFFSET (CASE WHEN @IsExport = 1 THEN 0 ELSE @FirstRec END) ROWS  
        FETCH NEXT (CASE WHEN @IsExport = 1 THEN 1000000 ELSE @PageSize END) ROWS ONLY; -- large number for export  
  
    END TRY  
    BEGIN CATCH  
        EXEC uspErrorHandling;  
    END CATCH  
END;

GO

