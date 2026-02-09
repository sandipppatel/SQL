CREATE TABLE [dbo].[NotificationNameMaster] (
    [NotificationID]        INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [NotificationName]      VARCHAR (150)    NULL,
    [NotificationSettingID] TINYINT          NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_NotificationNameMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    [NOtificationType]      INT              NULL,
    CONSTRAINT [PK_NotificationNameMaster] PRIMARY KEY CLUSTERED ([NotificationID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_NotificationNameMaster_NotificationSetting] FOREIGN KEY ([NotificationSettingID]) REFERENCES [dbo].[NotificationSetting] ([NotificationSettingID])
);


GO

EXECUTE sp_addextendedproperty @name = N'Owner', @value = N'Sandip Patel', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'NotificationNameMaster';


GO

EXECUTE sp_addextendedproperty @name = N'Description', @value = N'Sr.No	Requirement Desc	Reminder to Whom	US	Domestic	Main Properties/Columns	Action Taken
1	Candidate Apply on Job from Career Site	All TL and TR	Y	Y	CandidateID, CandidateName, RequirementID, RequirementCode	Save From SP
2	Interview Reminder before 1 hr from interview time.	Respective TL, RC	Y	Y(30 min)	Interview Datetime, CandidateID, CandidateName, RequirementID, RequirementCode, UserID(Interview Reminder For)	Job Run
3	Interview Followup after 3 hr from interview time.	Respective TL, RC	Y	Y	Interview Datetime, CandidateID, CandidateName, RequirementID, RequirementCode, UserID(Interview Reminder For)	Job Run
4	Current Submission Confirmation	respective TL, TR	Y	n	CandidateID, CandidateName, RequirementID, RequirementCode, USerID	Save From SP
5	Mornning Reminder of Today joining Consultant.	Respective TL, RC, HR, AM	Y	Y	EmploymentStartDate, UserID, CandidateID, CandidateName	Job Run
6	Evenning Reminder of Today joined Consultant with Feedback	Respective TL, RC, HR	Y	n	EmploymentStartDate, UserID, CandidateID, CandidateName	Job Run
7	Zero Submission of Requirement in Last 24 Hrs.	All TL and TR	Y	Y	RequirementID, RequirementCode, USerID	Job Run
', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'NotificationNameMaster';


GO

