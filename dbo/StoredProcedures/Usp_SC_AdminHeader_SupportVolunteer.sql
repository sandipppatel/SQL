

CREATE PROCEDURE[dbo].[Usp_SC_AdminHeader_SupportVolunteer]   
/*====================================================================    
Author  : Ravisha      
Created On : 02 May 2024      
Description : AdminHeader Training Completed details.      
====================================================================    

Srno.   UpdatedBy		UpdatedOn			Comment
1.		Brijesh			24-June-2025		@SearchText was not implement, fixed
*/  
@PageNo INT = 1,
@PageSize INT = 10,
@ActionID INT = 0,
@StartDate DATETIME = NULL,
@EndDate DATETIME = NULL,
@LocationID VARCHAR(1000) = '',
@CompanyID INT = 0,
@ClientID INT = 0,
@RequirementID INT = 0,
@DepartmentID INT = 0,
@CostCenterNumber VARCHAR(100) = NULL,
@OrderBy VARCHAR(50) = 'Name',
@SortBy VARCHAR(5) = 'ASC',
@SearchText VARCHAR(150) = '""',
@FilterText VARCHAR(250) = NULL ,
@IsFilterable bit = 0
AS
BEGIN
    BEGIN TRY
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        SET NOCOUNT ON;

        IF @PageSize IS NULL
        BEGIN
            SET @PageSize = 10;
        END;
		  DECLARE @PfizerID INT=0    
    select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1;  
	   
        DECLARE @firstRecord INT = (@PageNo - 1) * @PageSize;

        DECLARE @UseFullText BIT = 0;

        IF @SearchText IS NOT NULL AND LTRIM(RTRIM(@SearchText)) <> '' AND LTRIM(RTRIM(@SearchText)) <> '""'
        BEGIN
            SET @UseFullText = 1;
            IF @SearchText NOT LIKE '"%"'
            BEGIN
                SET @SearchText = '"' + @SearchText + '*"';
            END
        END

        DECLARE @sql NVARCHAR(MAX);

        SET @sql = N'
        ;WITH CTE AS (
            SELECT DISTINCT CMM.CommunityMemberID,
                   CASE 
                       WHEN CMP.FirstName IS NOT NULL AND CMP.FirstName <> '''' THEN CMP.FirstName + '' '' + ISNULL(CMP.LastName, '''') 
                       ELSE SUBSTRING(CMM.Email, 0, CHARINDEX(''@'', CMM.Email, 0)) 
                   END AS Name,
                   CMM.Email,
                   STUFF((SELECT '', '' + CRM.CommunityRoleText 
                          FROM CommunityMemberRoleTxn CRT WITH(NOLOCK)
                          INNER JOIN CommunityRoleMaster CRM WITH(NOLOCK) ON CRT.CommunityRoleID = CRM.CommunityRoleID
                          WHERE CMM.CommunityMemberID = CRT.CommunityMemberID
                          ORDER BY CommunityRoleText
                          FOR XML PATH('''')), 1, 1, '''') AS CommunityRole,
                   Candidates = (SELECT STUFF((SELECT '', '' + CCM.Email 
                                FROM CandidateMaster CCM WITH(NOLOCK) 
                                WHERE CCM.CandidateID = MAX(S.CandidateID) OR CCM.CandidateID = MIN(S.CandidateID)
                                ORDER BY Email FOR XML PATH('''')), 1, 1, '''')
                                 FROM Selection S WITH(NOLOCK)
                                 INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID AND MS.ActionTaken = 7
                                 INNER JOIN OfferAcceptedTxn OT WITH(NOLOCK) ON OT.MultipleSelectionID = MS.MultipleSelectionID
                                 INNER JOIN HiringBackgroundAndDrugCheck HABC WITH(NOLOCK) ON HABC.OfferAcceptedID = OT.OfferAcceptedID
                                 WHERE CMM.CommunityMemberID IN (HABC.Mentor, HABC.WorkBuddy, HABC.PeerBuddy)),
                   CandidateSupported = (SELECT COUNT(S.CandidateID) 
                                          FROM Selection S WITH(NOLOCK)
                                          INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID AND MS.ActionTaken = 7
                                          INNER JOIN OfferAcceptedTxn OT WITH(NOLOCK) ON OT.MultipleSelectionID = MS.MultipleSelectionID
                                          INNER JOIN HiringBackgroundAndDrugCheck HABC WITH(NOLOCK) ON HABC.OfferAcceptedID = OT.OfferAcceptedID
                                          WHERE CMM.CommunityMemberID IN (HABC.Mentor, HABC.WorkBuddy, HABC.PeerBuddy))
            FROM CommunityMemberMaster CMM
            INNER JOIN CommunityMemberRoleTxn CRT WITH(NOLOCK) ON CMM.CommunityMemberID = CRT.CommunityMemberID
            INNER JOIN CommunityRoleMaster CRM WITH(NOLOCK) ON CRT.CommunityRoleID = CRM.CommunityRoleID
            INNER JOIN CommunityMemberActivation CMA WITH(NOLOCK) ON CMM.CommunityMemberID = CMA.CommunityMemberID
            INNER JOIN CommunityClientMemberTxn CCMT WITH(NOLOCK) ON CCMT.CommunityMemberID = CMM.CommunityMemberID
            INNER JOIN CommunityClient CC WITH(NOLOCK) ON CC.CommunityClientID = CCMT.CommunityClientID
            INNER JOIN ClientMaster C WITH(NOLOCK) ON C.ClientID = CC.ClientID
            INNER JOIN ClientStatusTxn CST WITH(NOLOCK) ON CST.ClientID = C.ClientID
            LEFT JOIN CommunityMemberProfile CMP WITH(NOLOCK) ON CMP.CommunityMemberID = CMM.CommunityMemberID
            LEFT JOIN CommunityMemberLocation CML WITH(NOLOCK) ON CML.CommunityMemberID = CMM.CommunityMemberID
            LEFT JOIN CommunityMemberDepartment CMD WITH(NOLOCK) ON CMD.CommunityMemberID = CMM.CommunityMemberID
            LEFT JOIN DepartmentMaster DM WITH(NOLOCK) ON DM.DepartmentID = CMD.CommunityMemberDepartmentID
            WHERE CRM.IsActive = 1 AND CMA.IsActive = 1 AND CCMT.IsActive = 1 AND CC.IsActive = 1
                  AND C.IsActive = 1 AND CST.ClientStatusMasterId = 2
                  AND CAST(CMM.RegisteredDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, CMM.RegisteredDate) AS DATE) 
                      AND CAST(ISNULL(@EndDate, CMM.RegisteredDate) AS DATE)
				  AND ((@IsFilterable = 1 AND ((@PfizerID = @ClientID AND C.CompanyID = 14) OR (@PfizerID <> @ClientID))) OR (@IsFilterable = 0 AND C.CompanyID = @CompanyID))
                  AND ((@ClientID IS NOT NULL AND @ClientID <> 0 AND C.ClientID = @ClientID) 
                       OR (@ClientID IS NULL OR @ClientID = 0))
                  AND ((@LocationID IS NOT NULL AND CML.CityID IN (SELECT CAST(Data AS INT) FROM dbo.Split(@LocationID, '',''))) 
                       OR (@LocationID IS NULL))
                  AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND DM.DepartmentID = @DepartmentID)
                       OR (@DepartmentID IS NULL OR @DepartmentID = 0))
                  AND ((@LocationID IS NOT NULL AND CML.StateID IN (SELECT CAST(Data AS INT) FROM dbo.Split(@LocationID, '','')))
                       OR (@LocationID IS NULL))
            ' + CASE WHEN @UseFullText = 1 THEN '
                  AND (CONTAINS(CMM.Email, @SearchText) 
                       OR CONTAINS(CMP.FirstName, @SearchText) 
                       OR CONTAINS(CMP.LastName, @SearchText))' ELSE '' END + '
        )
        SELECT *, COUNT(CommunityMemberID) OVER() AS TotalCount
        FROM CTE
        ORDER BY CommunityMemberID DESC
        OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY OPTION (RECOMPILE);';

        EXEC sp_executesql @sql, 
             N'@SearchText NVARCHAR(150), @StartDate DATETIME, @EndDate DATETIME, @ClientID INT, @LocationID VARCHAR(1000), @DepartmentID INT, @firstRecord INT, @PageSize INT,@CompanyID INT,@PfizerID INT,@IsFilterable bit',
             @SearchText, @StartDate, @EndDate, @ClientID, @LocationID, @DepartmentID, @firstRecord, @PageSize,@CompanyID,@PfizerID,@IsFilterable;

        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH
END

GO

