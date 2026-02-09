CREATE view [dbo].[VW_RequirementCandidateMatch] as
SELECT 
    RM.CandidateID,
	CM.CompanyID as CandidateCompanyID,
	CM.ClientID AS CandidateClientID,
    CM.FirstName,
    CM.LastName,
    CM.Email,
    RM.RequirementID,
	R.ClientID as RClientID,
	R.CompanyID as RCompanyID,
	R.JobTitleID,
	R.JobTypeID,
	R.ClientJobTitle,
	R.RequirementOpenDate,
	R.RequirementCloseTentativeDate,
	R.RequirementDuration,
	R.DueDate,
	R.IsRemoteLocation,
	R.IsGlobal,
	R.CountryID,
    R.PositionsOpened,
    R.RequirementJobDescription,
	FORMAT(R.CreatedDate, 'yyyy-MM-dd') AS RCreatedOn,
	RM.Source,
    CAST(RM.Score AS DECIMAL(5,2)) AS MatchScore,
    FORMAT(RM.CreatedDate, 'yyyy-MM-dd') AS MatchGeneratedOn,
	R.CreatedBy,
	jtym.JobTypeText,
	jttm.JobTitleText,
	cgm.CategoryName,
	ctm.CountryName
FROM 
    ResumeMatch RM WITH (NOLOCK)
INNER JOIN CandidateMaster CM WITH (NOLOCK)ON CM.CandidateID = RM.CandidateID
INNER JOIN RequirementMaster R WITH (NOLOCK)ON R.RequirementID = RM.RequirementID
left join JobTypeMaster jtym WITH (NOLOCK)on jtym.JobTypeID = r.JobTypeID
left join JobTitleMaster jttm WITH (NOLOCK)on jttm.JobTitleID = r.JobTitleID
left join CategoryMaster cgm WITH (NOLOCK)on cgm.CategoryID = r.CategoryID
left join CountryMaster ctm WITH (NOLOCK)on ctm.CountryID = r.CountryID
where (r.IsDeleted is null or r.IsDeleted = 0) and cm.LastName is not null

GO

