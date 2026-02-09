
CREATE PROCEDURE [Usp_SC_Get_CompanyMaster] 
-- =============================================
-- Author: Nikita Shah
-- Create date	: 18-01-2016
-- Description	: CompanyMaster for individual CompanyID
-- Parameters	: Exec [Usp_Get_CompanyMaster] @CompanyID=4041
-- =============================================
-- Update : 
--   - Vaibhavi Raval on 19 May 2021 - added verifiedOn, RegisteredOn and update in CreatedBy - removed Self and added Company Contact Name
--   - Brett Wertz on 23 Nov 2021 - Added ShowEngagements flag
-- =============================================
@CompanyID INT = 0
AS
    BEGIN
        BEGIN TRY
            SET NOCOUNT ON;
            SELECT cm.CompanyID,
                cm.CompanyCode,
                cm.CompanyName,
                cm.IsActive,
                cms.CompanyMarketingSignatureText,
                cw.CompanyWebsiteText,
                cl.CompanyLogoID,
                cl.CompanyLogoName,
                cl.CompanyLogoImage,
                cm.IsVerify,
                Cm.Comments,
                STUFF (
                        (
                            SELECT ', '+CAST(BusinessTypeID AS VARCHAR(10))
                            FROM CompanyBusinessTypeTxn cbt
                            WHERE cbt.CompanyID = cm.CompanyID
                            FOR XML PATH(''), TYPE
                        ).value('.', 'NVARCHAR(MAX)'), 1, 2, ' ') CompanyBusinessTypeTxns,
                CM.ServiceOfferID,
                CM.CompanyTypeID, --Added by Drashti on 3rd DEC 2019
                CM.JobTitle, --Added by Drashti on 3rd DEC 2019
                CM.AboutCompany, --Added by Drashti on 3rd DEC 2019
                STUFF (
                        (
                            SELECT ','+CAST(cbtt.BusinessTypeID AS VARCHAR(4))
                            FROM [CompanyBusinessTypeTxn] cbtt
                            WHERE cbtt.CompanyID = cm.CompanyID
                            ORDER BY cbtt.CompanyBusinessTypeTxnID
                            FOR XML PATH(''), TYPE
                        ).value('.', 'VARCHAR(MAX)'), 1, 1, SPACE(0)) AS BusinessTypeIDs,
                STUFF (
                        (
                            SELECT ','+CAST(csst.SupportSvrID AS VARCHAR(4))
                            FROM [CompanySupportServicesTXN] csst
                            WHERE csst.CompanyID = cm.CompanyID
                            ORDER BY csst.CompanySupportSvrID
                            FOR XML PATH(''), TYPE
                        ).value('.', 'VARCHAR(MAX)'), 1, 1, SPACE(0)) AS SupportSvrIDs,
                STUFF (
                        (
                            SELECT ','+CAST(cpst.PopulationSupportID AS VARCHAR(4))
                            FROM [CompanyPopulationSupportTxn] cpst
                            WHERE cpst.CompanyID = cm.CompanyID
                            ORDER BY cpst.CompanyPopulationSupportTxnID
                            FOR XML PATH(''), TYPE
                        ).value('.', 'VARCHAR(MAX)'), 1, 1, SPACE(0)) AS PopulationSupportIDs,
                STUFF (
                        (
                            SELECT ','+CAST(cst.AgeGroupSupportID AS VARCHAR(4))
                            FROM [CompanyAgeGroupSupportTxn] cst
                            WHERE cst.CompanyID = cm.CompanyID
                            ORDER BY cst.CompanyAgeGroupSupportTxnID
                            FOR XML PATH(''), TYPE
                        ).value('.', 'VARCHAR(MAX)'), 1, 1, SPACE(0)) AS AgeGroupSupportIDs,
                cm.RCIUserID AS UserID,
                (SELECT TOP 1 ISNULL(DisplayUserName,'') FROM UserMaster WITH(NOLOCK) WHERE UserID = cm.VerifyBy) AS VerifyBy,
                --CASE WHEN cm.CreatedBy = -1 THEN 'Self' ELSE (SELECT TOP 1 ISNULL(DisplayUserName,'') FROM UserMaster WITH(NOLOCK) WHERE UserID = cm.CreatedBy) END AS CreatedBy
                CASE 
        WHEN cm.CreatedBy = 0 
                    THEN (
                        SELECT TOP 1 ISNULL(ContactPersonName,'') 
                        FROM CompanyContactTxn WITH (NOLOCK) 
                        WHERE CompanyID = cm.CompanyID) 
                    ELSE (
                        SELECT TOP 1 ISNULL(DisplayUserName,'') 
                        FROM UserMaster WITH(NOLOCK) 
                        WHERE UserID = cm.CreatedBy) 
                END AS CreatedBy,
                ClientAccountTypeID = cm.CompanyID,
                cm.CreatedDate,
                cm.VerifyDate AS VerifiedDate,
                cm.ShowEngagements,
				JobTitle = (SELECT TOP 1 JTM.JobTitleText FROM JobTitleMaster JTM WITH(NOLOCK) INNER JOIN UserMaster um WITH(NOLOCK)
				ON JTM.JobTitleID = um.JobTitleID
				 WHERE um.CompanyID = cm.CompanyID AND um.JobTitleID IS NOT NULL AND um.JobTitleID > 0)
            FROM CompanyMaster cm WITH (NOLOCK)
                LEFT OUTER JOIN CompanyWebsite cw WITH (NOLOCK) ON cm.CompanyID = cw.CompanyID
                LEFT OUTER JOIN CompanyMarketingSignature cms WITH (NOLOCK) ON cm.CompanyID = cms.CompanyID
                LEFT OUTER JOIN CompanyLogo cl WITH (NOLOCK) ON cm.CompanyID = cl.CompanyID
            WHERE cm.CompanyID = @CompanyID;
            
            SELECT cct.CompanyContactTxnID,
                CASE
                    WHEN cct.ContactPersonName IS NULL OR cct.ContactPersonName = '--'
                    THEN UM.DisplayUserName
                    ELSE cct.ContactPersonName
                END AS ContactPersonName,
                cct.OfficeNumber,
                cct.Fax,
                am.Address1,
                am.ZIPCode,
                am.ZIPCodeID,
                ISNULL(am.CityName, '')+','+ISNULL(am.StateShortName, '') AS FullAddress,
                Email = ISNULL(CCT.Email, UM.UserEmail),
                CCT.Title,
                jtm.JobTitleText,
                cct.PositionGroupMasterID
            FROM CompanyMaster cm WITH (NOLOCK)
            LEFT JOIN CompanyContactTxn cct ON cm.CompanyID = cct.CompanyID
            LEFT JOIN (
                SELECT CompanyID,
                    RoleID,
                    UserID,
                    UserName = REPLACE(DisplayUserName, '  ', ' ')
                FROM UserMaster WITH (NOLOCK)
                GROUP BY CompanyID,
                    RoleID,
                    UserID,
                    DisplayUserName
                ) Users ON Users.UserName = cct.ContactPersonName 
                AND Users.CompanyID = CCT.CompanyID
                AND Users.RoleID = 3
            LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = Users.UserID
            LEFT OUTER JOIN JobTitleMaster jtm WITH (NOLOCK) ON UM.JobTitleID = jtm.JobTitleID
            LEFT JOIN dbo.vw_SC_AddressDetail am WITH (NOLOCK) ON am.AddressID = cct.AddressID
            WHERE cct.CompanyID = @CompanyID AND cct.IsActive = 1
            ORDER BY CompanyContactTxnID ASC;
            
            SELECT csm.CompanyServerID,
                csm.ServerName,
                csm.Port,
                csm.IsSMTPOrPOP3,
                csm.IsSSLRequired,
                csm.IsActive
            FROM CompanyServerMaster csm WITH (NOLOCK)
            WHERE csm.CompanyID = @CompanyID;
            
            IF @CompanyId > 0 AND @CompanyId IS NOT NULL
                BEGIN
                    EXEC [Usp_GetAll_CompanyNotes] @CompanyId;
                    EXEC Usp_GetAll_CompanyReferralClients @CompanyId;
                    EXEC Usp_GetAll_UserMaster @CompanyID = @CompanyId;
                END;
        END TRY
        BEGIN CATCH
            EXEC dbo.Usperrorhandling;
        END CATCH;
    END;

GO

