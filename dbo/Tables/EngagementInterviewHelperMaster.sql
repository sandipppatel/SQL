CREATE TABLE [dbo].[EngagementInterviewHelperMaster] (
    [EngagementInterviewHelperID] INT              IDENTITY (1, 1) NOT NULL,
    [InterviewHelperName]         VARCHAR (50)     NOT NULL,
    [IsActive]                    BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]                   INT              NOT NULL,
    [CreatedDate]                 DATETIME         NOT NULL,
    [ModifiedBy]                  INT              NULL,
    [ModifiedDate]                DATETIME         NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EngagementInterviewHelperMaster] PRIMARY KEY CLUSTERED ([EngagementInterviewHelperID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

