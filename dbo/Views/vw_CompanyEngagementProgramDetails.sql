CREATE VIEW [dbo].[vw_CompanyEngagementProgramDetails]
-- =============================================
-- Author:      Brett Wertz
-- Create date: Jan-18-2022
-- Description: A view for all of the applicable Company Engagement Program details.
-- =============================================
AS
	SELECT CEME.CompanyEngagementModuleEntryID,
        CEP.CompanyID,
		CEP.CompanyEngagementProgramID,
		CEP.ProgramName,
        CEP.IsDefaultForCompany,
		EM.EngagementTypeID,
		EM.ModuleName,
		EM.OrderInEngagementProgram,
		EM.DependsOnPropertyName,
		EM.DependsOnPropertyValue,
		CEME.CompanyEngagementProgramModuleID,
		EME.EngagementModuleEntryID,
		EME.EngagementEntryTypeID,
		CEPM.EngagementModuleID,
		EET.RefMasterTableName,
		EET.RefObjPropType,
		EET.RefObjPropName,
		VCT.ViewControlTypeID,
		VCT.ControlTypeName,
		VCT.Autocomplete,
		VCT.Multiselect,
		EME.EntityLabel,
		EME.ToolTipText,
		EME.MinValue,
		EME.MaxValue,
		EME.MinLength,
		EME.MaxLength,
		EME.PlaceholderText,
		CEME.IsRequired,
		CEME.FillRow,
		CEME.OrderInRow,
		CEME.RowNumber,
		CEME.IsActive,
		CEME.CreatedBy,
		CEME.CreatedDate,
		CEME.ModifiedBy,
		CEME.ModifiedDate,
		COUNT(0) OVER () AS TotalCount
	FROM [dbo].[CompanyEngagementModuleEntry] CEME WITH (NOLOCK)
    INNER JOIN EngagementModuleEntry EME WITH (NOLOCK) ON CEME.EngagementModuleEntryID = EME.EngagementModuleEntryID
	INNER JOIN CompanyEngagementProgramModule CEPM WITH (NOLOCK) ON CEME.CompanyEngagementProgramModuleID = CEPM.CompanyEngagementProgramModuleID
	INNER JOIN CompanyEngagementProgram CEP WITH (NOLOCK) ON CEPM.CompanyEngagementProgramID = CEP.CompanyEngagementProgramID
	INNER JOIN EngagementModule EM WITH (NOLOCK) ON CEPM.EngagementModuleID = EM.EngagementModuleID
	INNER JOIN EngagementEntryType EET WITH (NOLOCK) ON EET.EngagementEntryTypeID = EME.EngagementEntryTypeID
	INNER JOIN ViewControlTypeMaster VCT WITH (NOLOCK) ON EET.ViewControlTypeID = VCT.ViewControlTypeID

GO

