CREATE FUNCTION [dbo].[UDF_IsHiringManagerRole]
(
    @UserID INT
)
RETURNS BIT
AS
BEGIN
    DECLARE @IsHM BIT = 0;

    IF EXISTS (
	SELECT 1 FROM UserMaster UM WITH (NOLOCK)
	INNER JOIN UserCommunityMappingTxn UCMT WITH (NOLOCK) ON UCMT.UserID = UM.UserID
	 WHERE UM.UserID = @UserID AND UM.RoleID IN (13, 22, 25)
	--UNION ALL
	--SELECT 1 FROM CommunityMemberMaster CMM WITH (NOLOCK)
 --    INNER JOIN CommunityMemberRoleTxn CMRT WITH (NOLOCK) ON 
	-- CMRT.CommunityMemberID = CMM.CommunityMemberID AND CMRT.CommunityRoleID IN (3,12,13)
	-- INNER JOIN UserCommunityMappingTxn UCMT WITH (NOLOCK) ON UCMT.CommunityMemberID = CMM.CommunityMemberID
 --    WHERE CMM.CommunityMemberID = @UserID
	)
        SET @IsHM = 1;

    RETURN @IsHM;
END;

GO

