
CREATE PROCEDURE [Usp_SC_Get_RequirementFeedbackStatus]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date:	 3 May 2022
-- Description:	to get all data of RequirementFeedbackStatusMaster
-- EXEC [Usp_SC_Get_RequirementFeedbackStatus] 2342
-- =============================================
-- Add the parameters for the stored procedure here
@RequirementID INT = 0
AS
    BEGIN
       SET NOCOUNT ON;
            BEGIN TRY
               SELECT 
			        RFST.Comment AS Comment,
                    --RFSM.RequirementFeedbackStatusMasterId,
                    --RFST.RequirementFeedbackStatusTxnId,
					convert(varchar, RFST.CreatedDate ,107)  CreatedDate,
                    --RFST.CreatedBy,
                    CASE
                        WHEN RFST.IsMemberOrUser = 1
                        THEN UM.DisplayUserName
                        ELSE CMP.FirstName+' '+CMP.LastName
                    END AS CreatedByUser,
                    RFSM.RequirementFeedbackStatusText,
                    CASE
                        WHEN RFST.IsMemberOrUser = 1
                        THEN
                        (
                        SELECT RoleName
                        FROM UserMaster U WITH (NOLOCK)
                        JOIN RoleMaster RM WITH (NOLOCK) ON UM.RoleID = RM.RoleID
                        WHERE U.UserID = (CASE
                                          WHEN RFST.ModifiedBy IS NULL
                                          THEN RFST.CreatedBy
                                          ELSE RFST.ModifiedBy
                                          END)
                        )
                        ELSE
                        (
                        SELECT TOP 1 CRM.CommunityRoleText
                        FROM CommunityMemberRoleTxn CMRT WITH (NOLOCK)
                        JOIN CommunityRoleMaster CRM WITH (NOLOCK) ON CMRT.CommunityRoleID = CRM.CommunityRoleID
                        WHERE CommunityMemberID = CMM.CommunityMemberID
                        ORDER BY CMRT.CommunityRoleID ASC
                        )
                        END AS CreatedOrModifiedByUserRole
                        FROM RequirementFeedbackStatusTxn RFST WITH (NOLOCK)
                        JOIN RequirementFeedbackStatusMaster RFSM WITH (NOLOCK) ON RFST.RequirementFeedbackStatusMasterId = RFSM.RequirementFeedbackStatusMasterId
                        LEFT JOIN UserMaster UM WITH (NOLOCK) ON RFST.CreatedBy = UM.UserID
                        LEFT JOIN CommunityMemberMaster CMM WITH (NOLOCK) ON RFST.CreatedBy = CMM.CommunityMemberID
                        LEFT JOIN CommunityMemberProfile CMP WITH (NOLOCK) ON CMP.CommunityMemberID = CMM.CommunityMemberID
                        WHERE RequirementID = @RequirementID
		                ORDER BY RFST.RequirementFeedbackStatusTxnId DESC;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

