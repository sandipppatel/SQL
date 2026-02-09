CREATE PROCEDURE [Beta_Usp_Career_Get_ContactMaster]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 14th June 2020
-- Description	: Get Record of dbo.ContactMaster
--Parameters	: Exec [Beta_Usp_Career_Get_ContactMaster] 
-- =============================================
@ContactID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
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
                    [IsActive]
             FROM [dbo].[ContactMaster] WITH (NOLOCK)
             WHERE ContactID = @ContactID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

