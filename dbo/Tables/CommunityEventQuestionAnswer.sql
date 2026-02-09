CREATE TABLE [dbo].[CommunityEventQuestionAnswer] (
    [CommunityEventQuestionAnswerID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityEventID]               INT              NOT NULL,
    [Question]                       NVARCHAR (MAX)   NOT NULL,
    [Answer]                         NVARCHAR (MAX)   NOT NULL,
    [IsActive]                       BIT              CONSTRAINT [DF_CommunityEventQuestionAnswer_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedBy]                      INT              CONSTRAINT [DF_CommunityEventQuestionAnswer_CreatedBy] DEFAULT ((0)) NOT NULL,
    [CreatedDate]                    DATETIME         CONSTRAINT [DF_CommunityEventQuestionAnswer_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                     INT              NULL,
    [ModifiedDate]                   DATETIME         NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityEventQuestionAnswer] PRIMARY KEY CLUSTERED ([CommunityEventQuestionAnswerID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityEventQuestionAnswer_CommunityEventMaster] FOREIGN KEY ([CommunityEventID]) REFERENCES [dbo].[CommunityEventMaster] ([CommunityEventID])
);


GO

