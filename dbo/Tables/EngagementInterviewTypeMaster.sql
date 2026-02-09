CREATE TABLE [dbo].[EngagementInterviewTypeMaster] (
    [EngagementInterviewTypeID] INT              IDENTITY (1, 1) NOT NULL,
    [InterviewTypeName]         VARCHAR (100)    NOT NULL,
    [IsActive]                  BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]                 INT              NOT NULL,
    [CreatedDate]               DATETIME         NOT NULL,
    [ModifiedBy]                INT              NULL,
    [ModifiedDate]              DATETIME         NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EngagementInterviewTypeMaster] PRIMARY KEY CLUSTERED ([EngagementInterviewTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

