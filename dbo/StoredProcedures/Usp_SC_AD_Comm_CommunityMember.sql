
CREATE PROCEDURE [Usp_SC_AD_Comm_CommunityMember] 
-- =============================================
-- Author:		vishakha Thorave
-- Create date:	22 feb 2022
-- Description:	To activate / deactivate community  member functionality
-- EXEC Usp_SC_AD_Comm_CommunityMembe 3474,0,3473
--added in tfs
--test
-- =============================================
-- Add the parameters for the stored procedure here
@CommunityMemberID           INT = 0,
@IsActive                    INT = 0,
@ModifiedByCommunityMemberID INT = 0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         DECLARE @ID INT= 0;
	    DECLARE @csv VARCHAR(MAX);
	    DECLARE @Email VARCHAR(255)
         BEGIN TRY
             IF EXISTS
             (
                 SELECT 1
                 FROM CommunityMemberMaster WITH (NOLOCK)
                 WHERE CommunityMemberID = @CommunityMemberID
             )
                AND @CommunityMemberID > 0
                 BEGIN
                     IF @IsActive > 0
                         BEGIN
                             BEGIN TRANSACTION;
                             UPDATE CommunityMemberActivation
                               SET
                                   IsActive = @IsActive,
                                   ActivationDate = GETDATE()
                             WHERE CommunityMemberID = @CommunityMemberID;
                             COMMIT TRANSACTION;
                             
                             SELECT @csv = COALESCE(@csv+',', '')+CAST(CMR.CommunityRoleID AS VARCHAR(5))
                             FROM CommunityMemberRoleTxn CMR WITH (NOLOCK)
                                  JOIN CommunityMemberMaster CMM WITH (NOLOCK) ON CMR.CommunityMemberID = CMM.CommunityMemberID
                             WHERE CMM.CommunityMemberID = @CommunityMemberID;
                             IF EXISTS
                             (
                                 SELECT ISNULL(1, 0)
                                 WHERE CHARINDEX('3', ','+@csv+',') > 1
                             )
                                 BEGIN
                                     SET @Email=
                                     (
                                         SELECT Email
                                         FROM CommunityMemberMaster WITH (NOLOCK)
                                         WHERE CommunityMemberID = @CommunityMemberID
                                     );
                                     BEGIN TRANSACTION;
                                     UPDATE UserMaster
                                       SET
                                           IsActive = @IsActive
                                     WHERE UserEmail = @Email;
                                     UPDATE CommunityMemberActivation
                                       SET
                                           IsActive = @IsActive,
                                           ActivationDate = GETDATE()
                                     WHERE CommunityMemberID = @CommunityMemberID;
                                     COMMIT TRANSACTION;
                                 END;
                         END;
                     ELSE
                         BEGIN
                             SELECT @csv = COALESCE(@csv+',', '')+CAST(CMR.CommunityRoleID AS VARCHAR(5))
                             FROM CommunityMemberRoleTxn CMR WITH (NOLOCK)
                                  JOIN CommunityMemberMaster CMM WITH (NOLOCK) ON CMR.CommunityMemberID = CMM.CommunityMemberID
                             WHERE CMM.CommunityMemberID = @CommunityMemberID;
                             --(
                             --SELECT MIN(CMR.CommunityRoleID)
                             --FROM CommunityMemberRoleTxn CMR WITH (NOLOCK)
       --     JOIN CommunityMemberMaster CMM WITH (NOLOCK) ON CMR.CommunityMemberID = CMM.CommunityMemberID
                             --WHERE CMM.CommunityMemberID = @CommunityMemberID
                             --SELECT @csv 
                             --SELECT 1 WHERE CHARINDEX('2', ',' + @csv + ',') > 1
                             --), 
                             DECLARE @CCID INT=
                             (
                                 SELECT CMT.CommunityClientID
                                 FROM CommunityClientMemberTxn CMT WITH (NOLOCK)
                                      JOIN CommunityMemberMaster CMM WITH (NOLOCK) ON CMT.CommunityMemberID = CMM.CommunityMemberID
                                 WHERE CMM.CommunityMemberID = @CommunityMemberID
                             );
                             IF EXISTS
                             (
                                 SELECT ISNULL(1, 0)
                                 WHERE CHARINDEX('1', ','+@csv+',') > 1
                             )
                                 BEGIN
                                     IF
                                     (
                                         SELECT COUNT(1)
                                         FROM CommunityMemberMaster CMM WITH (NOLOCK)
                                              JOIN CommunityMemberRoleTxn CMR WITH (NOLOCK) ON CMM.CommunityMemberID = CMR.CommunityMemberID
                                              JOIN CommunityClientMemberTxn CMT WITH (NOLOCK) ON CMT.CommunityMemberID = CMM.CommunityMemberID
                                              JOIN CommunityMemberActivation CMA WITH (NOLOCK) ON CMA.CommunityMemberID = CMM.CommunityMemberID
                                         WHERE CMR.CommunityRoleID = 1
                                               AND CMT.CommunityClientID = @CCID
                                               AND CMA.IsActive = 1
                                     ) > 1
                                         BEGIN
                                             BEGIN TRANSACTION;
                                             UPDATE CommunityMemberActivation
                                               SET
                                                   IsActive = @IsActive,
                                                   DeactivationDate = GETDATE(),
                                                   ModifiedByCommunityMemberID = @ModifiedByCommunityMemberID
                                             WHERE CommunityMemberID = @CommunityMemberID;
                                             COMMIT TRANSACTION;
                                         END;
                                     ELSE
                                         BEGIN
                                             SELECT-1;
                                         END;
                                 END;
                             ELSE
                             IF EXISTS
                             (
                                 SELECT ISNULL(1, 0)
                                 WHERE CHARINDEX('3', ','+@csv+',') > 1 OR CHARINDEX('9', ','+@csv+',') > 1
                             )
                                 BEGIN
                                     SET @Email=
                                     (
                                         SELECT Email
                                         FROM CommunityMemberMaster WITH (NOLOCK)
                                         WHERE CommunityMemberID = @CommunityMemberID
                                     );
                                     BEGIN TRANSACTION;
                                     UPDATE UserMaster
                                       SET
                                           IsActive = @IsActive
                                     WHERE UserEmail = @Email;
                                     UPDATE CommunityMemberActivation
                                       SET
                                           IsActive = @IsActive,
                                           DeactivationDate = GETDATE()
                                     WHERE CommunityMemberID = @CommunityMemberID;
                                     COMMIT TRANSACTION;
                                 END;
                             ELSE
                                 BEGIN
                                     BEGIN TRANSACTION;
                                     UPDATE CommunityMemberActivation
                                       SET
                                           IsActive = @IsActive,
                                           DeactivationDate = GETDATE()
                                     WHERE CommunityMemberID = @CommunityMemberID;
                                     COMMIT TRANSACTION;
                                 END;;
                         END;
                     SET @ID = @CommunityMemberID;
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 ROLLBACK TRANSACTION;
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

