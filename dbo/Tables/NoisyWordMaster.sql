CREATE TABLE [dbo].[NoisyWordMaster] (
    [NoisyWordID]   INT              IDENTITY (1, 1) NOT NULL,
    [NoisyWordText] VARCHAR (250)    NOT NULL,
    [CreatedBy]     INT              NOT NULL,
    [CreatedDate]   DATETIME         NOT NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_NoisyWordMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_NoisyWordMaster] PRIMARY KEY CLUSTERED ([NoisyWordID] ASC) WITH (FILLFACTOR = 90)
);


GO

