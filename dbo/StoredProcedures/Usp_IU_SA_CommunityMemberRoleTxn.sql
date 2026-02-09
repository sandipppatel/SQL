

CREATE PROCEDURE [Usp_IU_SA_CommunityMemberRoleTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 10-08-2021
-- Description:	Assign addional role
-- =============================================
@CommunityMemberID AS INT = 0,
@CommunityRoleIDs AS NVARCHAR(1000) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
		INSERT INTO [dbo].[CommunityMemberRoleTxn]
           ([CommunityMemberID]
           ,[CommunityRoleID]
           ,[CreatedDate]          
           ,[IsApproved]
           ,[CreatedBy]) SELECT @CommunityMemberID, Data, GETDATE(), 1,  @CommunityMemberID  FROM [dbo].[Split](@CommunityRoleIDs, ',') 
		COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

