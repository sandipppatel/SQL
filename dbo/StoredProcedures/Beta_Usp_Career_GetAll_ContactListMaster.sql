CREATE PROCEDURE [Beta_Usp_Career_GetAll_ContactListMaster]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 13th June 2020
-- Description	: Get All Record of dbo.ContactListMaster
--Parameters	: Exec [Beta_Usp_Career_GetAll_ContactListMaster] 
-- =============================================

@PageNo    INT      = 1,
@PageSize  INT      = 10,
@StartDate DATETIME = NULL,
@EndDate   DATETIME = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @FirstRec INT;
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;
             SELECT ContactListID,
                    ContactListName,
                    IsActive,
                    CASE
                        WHEN IsActive = 1
                        THEN 'Active'
                        WHEN IsActive = 0
                        THEN 'Inactive'
                    END ContactListStatus,
             (
                 SELECT DisplayUserName
                 FROM UserMaster WITH (NOLOCK)
                 WHERE UserID = ISNULL(ModifiedBy, CreatedBy)
             ) AS CreatedOrModifiedByName,
                    ISNULL(ModifiedDate, CreatedDate) AS CreatedOrModifiedDate,
                    COUNT(0) OVER() AS TotalCount
             FROM ContactListMaster WITH (NOLOCK)
             WHERE(((@StartDate IS NOT NULL
                     AND CAST(ISNULL(ModifiedDate, CreatedDate) AS DATE) >= CAST(@StartDate AS DATE))
                    OR (@StartDate IS NULL
                        AND 1 = 1))
                   AND ((@EndDate IS NOT NULL
                         AND CAST(ISNULL(ModifiedDate, CreatedDate) AS DATE) <= CAST(@EndDate AS DATE))
                        OR (@EndDate IS NULL
                            AND 1 = 1)))
             ORDER BY CreatedDate DESC
             OFFSET @FirstRec ROWS FETCH NEXT @pageSize ROWS ONLY
             OPTION(RECOMPILE);
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

