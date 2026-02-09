CREATE TABLE [dbo].[TempInterviewdetail] (
    [InterviewDetailID]            INT              IDENTITY (1, 1) NOT NULL,
    [InterviewID]                  INT              NOT NULL,
    [ClientHiringManagerID]        INT              NULL,
    [InterviewAppeal]              INT              NOT NULL,
    [InterviewType]                INT              NOT NULL,
    [InterviewDateTime]            DATETIME         NOT NULL,
    [DressCode]                    VARCHAR (100)    NULL,
    [Notes]                        VARCHAR (MAX)    NULL,
    [ClientFeedbackDescription]    VARCHAR (MAX)    NULL,
    [CandidateFeedbackDescription] VARCHAR (MAX)    NULL,
    [InterviewResultID]            INT              NOT NULL,
    [RefDocumentFile]              VARBINARY (MAX)  NULL,
    [RefDocumentName]              VARCHAR (300)    NULL,
    [RefDocumentType]              VARCHAR (255)    NULL,
    [PhoneNumber]                  VARCHAR (15)     NULL,
    [PhoneTypeID]                  INT              NULL,
    [AddressID]                    INT              NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_TempInterviewdetail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL
);


GO

