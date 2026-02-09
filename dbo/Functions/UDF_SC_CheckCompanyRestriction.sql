CREATE FUNCTION [dbo].[UDF_SC_CheckCompanyRestriction] (    
/*    
   Author  : Brajesh Kumar    
   Create date :     
    
Sr.     Updated By      Updated on    Comment    
1.       Brijesh  26-Feb-2024   Commented requirement's account manager and added client's account manager for candidate visibility    
*/    
    @FormID INT,    
    @CandidateID INT,    
    @UserID INT,    
    @RequirementID INT    
)    
RETURNS BIT    
AS    
BEGIN    
    DECLARE @RestrictVisibility BIT = 1; -- Default Restricted    
 DECLARE @CompanyID INT = NULL;    
    -- @FormID(1) - Candidate List and assign candidate List    
    -- @FormID(2) - Candidate Details Page    
    -- @FormID(3) - Matches    
    -- @FormID(4) - Onboarding and Hired    
    
    -- Check if the user is permitted    
    IF (@CandidateID IS NOT NULL AND @CandidateID > 0)    
    BEGIN    
     IF(@CompanyID IS NULL OR @CompanyID = 0)    
  BEGIN    
     SELECT TOP 1 @CompanyID = candcomp.CompanyID    
        FROM CandidateCompanyMaster candcomp with (nolock)    
        WHERE candcomp.candidateid = @CandidateID AND candcomp.StatusID = 2 AND candcomp.IsActive = 1;    
  END    
        IF EXISTS (    
                SELECT 1    
                FROM CompanyMaster co WITH (NOLOCK)    
                WHERE co.CompanyId = @CompanyID    
                  AND co.RestrictVisibility = 1    
            )    
        BEGIN    
            IF (    
                @UserID IS NOT NULL AND    
                (    
                    (@FormID IN (1, 2, 3) AND EXISTS (    
                        SELECT 1    
                        FROM vw_UserRoleInfo UM WITH(NOLOCK)    
                        WHERE UM.UserID = @UserID    
                          AND (UM.RoleID = 1 OR UM.CompanyUserTypeID IN (2, 3,4))    
                    )) OR    
                    (@FormID = 4 AND EXISTS (    
                        SELECT 1    
                        FROM vw_SC_UserRoleInfo UM WITH(NOLOCK)    
                        WHERE UM.UserID = @UserID    
                          AND (UM.RoleID IN (1, 6, 8) OR UM.CompanyUserTypeID IN (2, 3,4))    
                    ))    
                )    
            )    
            BEGIN    
                SET @RestrictVisibility = 0;    
            END    
            ELSE IF (    
                (@FormID = 3 OR @FormID = 4) AND    
                @UserID IS NOT NULL AND    
                @RequirementID IS NOT NULL AND    
                EXISTS (    
                   SELECT 1    
    FROM RequirementMaster RM WITH (NOLOCK)    
    WHERE RM.RequirementID = @RequirementID    
        AND (    
            EXISTS (    
                --SELECT 1    
                --FROM RequirementUserTxn RUM WITH (NOLOCK)    
                --WHERE RM.RequirementID = RUM.RequirementID    
                --  AND RUM.Accountmanager = @UserID    
        
    --For Employer Account Manager    
     SELECT 1    
                FROM ClientHolding CHM WITH (NOLOCK)    
                WHERE RM.ClientID = CHM.ClientID    
                  AND CHM.AccountManagerID = @UserID    
            )    
            OR    
            EXISTS (    
                SELECT 1    
                FROM ProgramTeamTxn PM WITH (NOLOCK)    
                WHERE RM.CLIENTID = PM.ClientID    
                  AND PM.USERID = @UserID    
            )    
        )    
                )    
            )    
            BEGIN    
                SET @RestrictVisibility = 0;    
            END    
        END    
        ELSE    
        BEGIN    
            SET @RestrictVisibility = 0;    
        END    
     END    
  ELSE    
        BEGIN    
            SET @RestrictVisibility = 0;    
        END    
    RETURN @RestrictVisibility;    
END;

GO

