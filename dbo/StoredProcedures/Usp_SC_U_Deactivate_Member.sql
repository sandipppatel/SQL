
CREATE PROCEDURE[Usp_SC_U_Deactivate_Member]
-- =============================================
-- Author		:Haresh Kyada
-- Create date	:02 FEB 2023
-- Description	:Deactivate/Reactive Member Profile from group by admin
-- =============================================
@CommunityMemberID INT= 0
,@CreatedBy INT=0
,@IsActive BIT=0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
			
			UPDATE CommunityMemberGroup SET IsActive=@IsActive  WHERE CommunityMemberID=@CommunityMemberID

			UPDATE CommunityMemberActivation SET IsActive=@IsActive,ModifiedByCommunityMemberID=@CreatedBy,DeactivationDate=GETDATE()
			WHERE CommunityMemberID=@CommunityMemberID
						
			SELECT @CommunityMemberID
         END TRY
         BEGIN CATCH
             SELECT 0;
             IF @@TRANCOUNT > 0
                 ROLLBACK TRANSACTION;
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

