
CREATE PROCEDURE [Usp_SC_Get_ServiceProvider]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	22-11-2017
-- Description:	To get supportagency details
-- EXEC Usp_SC_Get_ServiceProvider 625
-- =============================================

-- Add the parameters for the stored procedure here
--@UserId INT = 0
@Email VARCHAR(255) = NULL
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         BEGIN TRY
             -- Insert statements for procedure here
             --      SELECT DISTINCT TOP 1 UM.UserID,
             --                            UserEmail,
             --                            RoleID,
             --                            UM.IsActive,
             --                            IsRemote,
             --                            DisplayUserName,
             --                            WorkPhone,
             --                            UM.CompanyID,
             --                            IsCallScriptEnabled,
             --                            LocationID,
             --                            CellPhone,
             --                            UM.CityID,
             --                            StateID,
             --                            CW.CompanyWebsiteText,
             --      (
             --          SELECT TOP 1 Address1
             --          FROM AddressMaster AM
             --               JOIN CompanyContactTxn CCT ON CCT.CompanyID = CM.CompanyID
             --          ORDER BY AM.AddressID DESC
             --      ) AS [Address],
             --                            ZM.ZIPCode AS [ZipCode],
             --                            CM.CompanyName,
             --                            ClientM.ClientID,
             --      (
             --          SELECT TOP 1 ContactPersonName
             --          FROM AddressMaster AM
             --               JOIN CompanyContactTxn CCT ON CCT.CompanyID = CM.CompanyID
             --          ORDER BY AM.AddressID DESC
             --      ) AS AuthorizedOfficer,
             --                            ClientM.DailyContactPerson,
             --                            US.ProfileUrl AS LinkedInProfileUrl,
             --                            ClientM.AboutCompany,
             --STUFF((SELECT distinct ',' + CAST(CST.SupportSvrID as VARCHAR(100))
             --  FROM TheSpectrumCareers.dbo.ClientSupportServicesTXN CST
             --  WHERE CST.ClientID = ClientM.ClientID
             --     FOR XML PATH(''), TYPE
             --     ).value('.', 'NVARCHAR(MAX)')
             -- ,1,1,'') AS SelectedSupportServices
             --      FROM UserMaster AS UM WITH (NOLOCK)
             --           LEFT JOIN UserCompanyTxn AS UCT WITH (NOLOCK) ON UM.UserID = UCT.UserID
             --           LEFT JOIN CompanyMaster CM WITH (NOLOCK) ON CM.CompanyID = UM.CompanyID
             --           LEFT JOIN CompanyWebsite AS CW WITH (NOLOCK) ON UM.CompanyID = CW.CompanyID
             --           LEFT JOIN UserSocialSite AS US WITH (NOLOCK) ON UM.UserID = US.UserId			   
             --           LEFT JOIN TheSpectrumCareers.dbo.WorkSpaceMaster WM WITH (NOLOCK) ON WM.Email = UM.UserEmail
             --           LEFT JOIN TheSpectrumCareers.dbo.ClientMaster ClientM WITH (NOLOCK) ON ClientM.WorkSpaceID = WM.WorkSpaceID
             --           LEFT JOIN TheSpectrumCareers.dbo.ClientAddress CA WITH (NOLOCK) ON ClientM.ClientID = CA.ClientID
             --           LEFT JOIN ZIPCodeMaster AS ZM WITH (NOLOCK) ON ZM.ZIPCodeID =
             --      (
             --          SELECT TOP 1 AM.ZIPCodeID
             --          FROM AddressMaster AM
             --               JOIN CompanyContactTxn CCT ON CCT.CompanyID = CM.CompanyID
             --          ORDER BY AM.AddressID DESC
             --      )
             --           LEFT JOIN TheSpectrumCareers.dbo.WorkSpaceLinkedinTxn AS WL WITH (NOLOCK) ON WL.WorkSpaceId = WM.WorkSpaceID
             --      WHERE UM.UserID = @UserId;

             SELECT Email AS UserEmail,
                    [DisplayUserName],
                    [WorkPhone],
                    [CompanyWebSite] AS CompanyWebsiteText,
                    [Address],
                    [ZipCode],
                    [CompanyName],
                    [AuthorizedOfficer],
                    [DailyContact] AS DailyContactPerson,
                    [LinkedInProfile] AS LinkedInProfileUrl,
                    [AboutCompany]
             FROM MarketingEmail WITH (NOLOCK)
             WHERE Email = @Email
                   AND (@Email IS NOT NULL
                        OR @Email <> '');
             EXEC Usp_SA_GetPromoCode;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

