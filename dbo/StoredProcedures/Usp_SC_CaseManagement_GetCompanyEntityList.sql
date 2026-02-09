

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [Usp_SC_CaseManagement_GetCompanyEntityList]
	@ID INT = 0
	
AS
BEGIN

	BEGIN TRY

		-- SET NOCOUNT ON added to prevent extra result sets from
		-- interfering with SELECT statements.
		SET NOCOUNT ON;

		if(@ID = 0)
		Begin
			--select ce.*,m.[Value] as CompanyName, m1.[Value] as EntityName
			--from CaseManagementClientEntity ce
			--join CaseManagementMasterList m on ce.ClientID = m.MasterListID and m.[Name] = 'Company' and m.IsActive = 1
			--join CaseManagementMasterList m1 on ce.EntityID = m1.MasterListID and m1.[Name] = 'Entity' and m1.IsActive = 1
			SELECT  ce1.ClientID,m.[Value] as CompanyName--,ce1.IsActive
					,STUFF((SELECT ', ' + CAST(m1.[Value] AS VARCHAR(100)) 
					from CaseManagementClientEntity ce WITH(NOLOCK)
					join CaseManagementMasterList m1 WITH(NOLOCK) on ce.EntityID = m1.MasterListID and m1.[Name] = 'Entity' and ce.IsActive = 1 and m1.IsActive = 1
					WHERE ce.ClientID = ce1.ClientID
					FOR XML PATH(''), TYPE)
					.value('.','NVARCHAR(MAX)'),1,2,' ') EntityName
					,STUFF((SELECT ', ' + CAST(m1.MasterListID AS VARCHAR(100))
					from CaseManagementClientEntity ce WITH(NOLOCK)
					join CaseManagementMasterList m1 WITH(NOLOCK) on ce.EntityID = m1.MasterListID and m1.[Name] = 'Entity' and ce.IsActive = 1 and m1.IsActive = 1
					WHERE ce.ClientID = ce1.ClientID
					FOR XML PATH(''), TYPE)
					.value('.','NVARCHAR(MAX)'),1,2,' ') EntityID
			FROM CaseManagementClientEntity ce1 WITH(NOLOCK)
			join CaseManagementMasterList m WITH(NOLOCK) on ce1.ClientID = m.MasterListID and m.[Name] = 'Company' and m.IsActive = 1
			join CaseManagementMasterList m2 WITH(NOLOCK) on ce1.EntityID = m2.MasterListID and m2.[Name] = 'Entity' and m2.IsActive = 1
			Where ce1.IsActive = 1
			GROUP BY ce1.ClientID,m.[Value]--,ce1.IsActive

		End
		Else
		Begin
			--select ce.*,m.[Value] as CompanyName, m1.[Value] as EntityName
			--from CaseManagementClientEntity ce
			--join CaseManagementMasterList m on ce.ClientID = m.MasterListID and m.[Name] = 'Company' and m.IsActive = 1
			--join CaseManagementMasterList m1 on ce.EntityID = m1.MasterListID and m1.[Name] = 'Entity' and m1.IsActive = 1
			--Where ce.CompanyEntityID = @ID

			SELECT  ce1.ClientID,m.[Value] as CompanyName--,ce1.IsActive
					,STUFF((SELECT ', ' + CAST(m1.[Value] AS VARCHAR(100)) 
					from CaseManagementClientEntity ce WITH(NOLOCK)
					join CaseManagementMasterList m1 WITH(NOLOCK) on ce.EntityID = m1.MasterListID and m1.[Name] = 'Entity' and ce.IsActive = 1 and m1.IsActive = 1
					WHERE ce.ClientID = ce1.ClientID
					FOR XML PATH(''), TYPE)
					.value('.','NVARCHAR(MAX)'),1,2,' ') EntityName
					,STUFF((SELECT ', ' + CAST(m1.MasterListID AS VARCHAR(100))
					from CaseManagementClientEntity ce WITH(NOLOCK)
					join CaseManagementMasterList m1 WITH(NOLOCK) on ce.EntityID = m1.MasterListID and m1.[Name] = 'Entity' and ce.IsActive = 1 and m1.IsActive = 1
					WHERE ce.ClientID = ce1.ClientID
					FOR XML PATH(''), TYPE)
					.value('.','NVARCHAR(MAX)'),1,2,' ') EntityID
			FROM CaseManagementClientEntity ce1 WITH(NOLOCK)
			join CaseManagementMasterList m WITH(NOLOCK) on ce1.ClientID = m.MasterListID and m.[Name] = 'Company' and m.IsActive = 1
			join CaseManagementMasterList m2 WITH(NOLOCK) on ce1.EntityID = m2.MasterListID and m2.[Name] = 'Entity' and m2.IsActive = 1
			Where ce1.ClientID = @ID and ce1.IsActive = 1
			GROUP BY ce1.ClientID,m.[Value]--,ce1.IsActive

		End

	END TRY
    BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH
END

GO

