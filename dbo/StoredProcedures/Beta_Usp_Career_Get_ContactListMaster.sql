CREATE PROCEDURE [Beta_Usp_Career_Get_ContactListMaster]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 13th June 2020
-- Description	: Get Record of dbo.ContactListMaster
--Parameters	: Exec [Beta_Usp_Career_Get_ContactListMaster] 
-- =============================================
@ContactListID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT ContactListID,
                    ContactListName,
                    IsActive
             FROM ContactListMaster WITH (NOLOCK)
             WHERE ContactListID = @ContactListID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

