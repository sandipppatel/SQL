CREATE TABLE [dbo].[SurveyProgramHiringManager] (
    [SurveyProgramHiringManagerId]      INT              IDENTITY (1, 1) NOT NULL,
    [Name]                              NVARCHAR (128)   NOT NULL,
    [WWID]                              NVARCHAR (128)   NOT NULL,
    [Title]                             NVARCHAR (64)    NOT NULL,
    [Department]                        NVARCHAR (64)    NOT NULL,
    [OperatingCompany]                  NVARCHAR (64)    NOT NULL,
    [ManagerName]                       NVARCHAR (128)   NOT NULL,
    [Location]                          NVARCHAR (128)   NOT NULL,
    [Phone]                             NVARCHAR (15)    NOT NULL,
    [Email]                             NVARCHAR (64)    NOT NULL,
    [IsAdaErgMember]                    BIT              NOT NULL,
    [ParticipationReason]               NVARCHAR (1024)  NOT NULL,
    [Interests]                         NVARCHAR (1024)  NOT NULL,
    [IUTrainingStatus]                  NVARCHAR (64)    NOT NULL,
    [InterestInPeerBuddyOrMentorStatus] NVARCHAR (32)    NOT NULL,
    [TenantMasterId]                    INT              NOT NULL,
    [SurveyStartDateTimeUtc]            DATETIME         NOT NULL,
    [SurveyCompletedDateTimeUtc]        DATETIME         NOT NULL,
    [LinkID]                            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SurveyProgramHiringManager] PRIMARY KEY CLUSTERED ([SurveyProgramHiringManagerId] ASC) WITH (FILLFACTOR = 90)
);


GO

