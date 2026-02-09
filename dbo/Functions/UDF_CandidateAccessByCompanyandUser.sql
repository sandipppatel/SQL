
CREATE FUNCTION [dbo].[UDF_CandidateAccessByCompanyandUser]
/*
--==============================================================
--Author		: Sandip Patel.
--Updated On	: 05/May/2020
--Description	: Search for Candidate Access based on Uses Role and it's Company...............
--==============================================================
-- Updates: 
-- - Brett Wertz - Mar 17 2022
--     Added support for new University Roles and returning candidates that the role has the authority to see
--==============================================================
*/
(
    @UserID INT
)
RETURNS @CandidateID Table (CID int ) 
AS
BEGIN
    
    DECLARE @RoleID INT= 0,@CID VARCHAR(100) =  COALESCE((Select [dbo].[UDF_GetCompanyIDs]()) + ',', ''),@IsSACompany bit = 0;

    IF @UserID > 0
            BEGIN
                SET @RoleID =
                (
                    SELECT RoleID
                    FROM UserMaster WITH (NOLOCK)
                    WHERE UserID = @UserID
                );
            END;
    IF EXISTS (SELECT 1 FROM UserMaster WITH (NOLOCK) WHERE UserID = @UserID )
        BEGIN
            SET @IsSACompany = 1;
        END
    ELSE
        BEGIN
            SET @IsSACompany = 0;
        END


-----------    IF @RoleID IN(4, 5) AND (@IsSACompany = 1)  ------------SourceAbled
    IF @RoleID IN (13,54,55)  AND (@IsSACompany = 1)  ------------
        BEGIN
            Insert into @CandidateID(CID)
            SELECT CandidateID FROM 
            CandidateMaster CM WITH(NOLOCK)
            WHERE  ( NOT Exists (Select 1 from dbo.Split(@CID,',') where data = CM.CompanyID)
            --CM.CompanyID NOT IN (SELECT ISNULL(CAST(Data AS INT),0) FROM   dbo.Split(@CID,','))
            AND EXISTS (SELECT CandidateID
                    FROM vw_CandidateOfOtherSupplierForTLTR a WITH (NOLOCK)
                    WHERE a.CandidateID = CM.CandidateID AND a.UserID = @UserID))
                OR 
                (Exists (Select 1 from dbo.Split(@CID,',') where data = CM.CompanyID)
                --CM.CompanyID IN (SELECT ISNULL(CAST(Data AS INT),0) FROM   dbo.Split(@CID,',')) 
                and 1 = 1)
            
        END 
  --------------  ELSE IF (@RoleID IN (18,19,20) AND @IsSACompany = 0)  ------------SourceAbled
    ELSE IF (@RoleID IN (65,64,66) AND @IsSACompany = 0)
        BEGIN
            IF (@RoleID = 18) -- Administrators should see all candidates in the University
                BEGIN
                    INSERT INTO @CandidateID (CID)
                    SELECT CandidateID 
                    FROM CandidateMaster CM WITH (NOLOCK)
                    WHERE CM.CompanyID = (SELECT CompanyID FROM UserMaster WITH (NOLOCK) WHERE UserID = @UserID)
                END
            ELSE -- The other University Roles should only see the candidates that they have authority to see
                BEGIN 
                    INSERT INTO @CandidateID (CID)
                    SELECT CandidateID 
                    FROM CandidateMaster CM WITH (NOLOCK)
                    WHERE CM.CompanyID = (SELECT CompanyID FROM UserMaster WITH (NOLOCK) WHERE UserID = @UserID)
                        AND AssignedJobCoach IN (SELECT UserID FROM [dbo].[UDF_Get_UserByAuthorityAlongWithSelf](@UserID))
                END
        END
    ------------ELSE IF (@RoleID NOT IN(4, 5) OR @IsSACompany = 0) ------------SourceAbled
    ELSE IF (@RoleID NOT IN (13,54,55) OR @IsSACompany = 0) ------------
        BEGIN
            Insert into @CandidateID(CID)
            SELECT CandidateID FROM CandidateMaster CM WITH(NOLOCK) 
            WHERE 1 = 1
        END


    Return  
END

GO

