CREATE TABLE [dbo].[CandidateBulkUploadRequestMaster] (
    [CandidateBulkUploadRequestMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [CompanyID]                          INT              CONSTRAINT [DF__Candidate__Compa__5F38A2FA] DEFAULT ((1)) NOT NULL,
    [CompanyName]                        VARCHAR (500)    NOT NULL,
    [Email]                              VARCHAR (255)    NOT NULL,
    [UserID]                             INT              NOT NULL,
    [CompanyTypeID]                      INT              NOT NULL,
    [CountryID]                          INT              CONSTRAINT [DF__Candidate__Count__602CC733] DEFAULT ((1)) NOT NULL,
    [CreatedDate]                        DATETIME         CONSTRAINT [DF__Candidate__Creat__6120EB6C] DEFAULT (getdate()) NOT NULL,
    [RequestStatus]                      VARCHAR (100)    CONSTRAINT [DF__Candidate__Reque__62150FA5] DEFAULT ('Pending') NOT NULL,
    [ModifiedDate]                       DATETIME         NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__Candidat__2814A5A87BF3E023] PRIMARY KEY CLUSTERED ([CandidateBulkUploadRequestMasterID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK__Candidate__Count__63FD5817] FOREIGN KEY ([CountryID]) REFERENCES [dbo].[CountryMaster] ([CountryID])
);


GO

