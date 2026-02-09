CREATE TABLE [dbo].[AdditionalCompensationMaster] (
    [AdditionalCompensationID]   INT              IDENTITY (1, 1) NOT NULL,
    [AdditionalCompensationText] NVARCHAR (100)   NOT NULL,
    [CreateBy]                   INT              NULL,
    [CreatedDate]                DATETIME         CONSTRAINT [DF_AdditionalCompensationMaster_CreatedDate] DEFAULT (getdate()) NULL,
    [ModifiedBy]                 INT              NULL,
    [ModifiedDate]               DATETIME         NULL,
    [CompanayID]                 INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AdditionalCompensationMaster] PRIMARY KEY CLUSTERED ([AdditionalCompensationID] ASC) WITH (FILLFACTOR = 90)
);


GO

