CREATE PROCEDURE [Beta_Usp_Career_GetAll_ContactMaster]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 14th June 2020
-- Description	: Get All Record of dbo.ContactMaster
--Parameters	: Exec [Beta_Usp_Career_GetAll_ContactMaster] 
-- =============================================

@PageNo        INT = 1,
@PageSize      INT = 10,
@ContactListID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @FirstRec INT;
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;
             SELECT [ContactID],
                    [ContactListID],
                    [ContactCreatedTypeID],
                    [FirstName],
                    [LastName],
                    [Email],
                    [Mobile],
                    [CreatedBy],
                    [CreatedDate],
                    [ModifiedBy],
                    [ModifiedDate],
                    [IsActive],
                    CASE
                        WHEN IsActive = 1
                        THEN 'Active'
                        WHEN IsActive = 0
                        THEN 'Inactive'
                    END ContactStatus,
             (
                 SELECT DisplayUserName
                 FROM UserMaster WITH (NOLOCK)
                 WHERE UserID = ISNULL(ModifiedBy, CreatedBy)
             ) AS CreatedOrModifiedByName,
                    ISNULL(ModifiedDate, CreatedDate) AS CreatedOrModifiedDate,
                    COUNT(0) OVER() AS TotalCount
             FROM ContactMaster WITH (NOLOCK)
             WHERE ContactListID = @ContactListID
             ORDER BY FirstName ASC
             OFFSET @FirstRec ROWS FETCH NEXT @pageSize ROWS ONLY
             OPTION(RECOMPILE);
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

