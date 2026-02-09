  
CREATE VIEW [dbo].[vw_CandidateBasicSearch] WITH SCHEMABINDING  
AS  
SELECT CM.CandidateID,   
 isnull(Cm.FirstName, '') + ' ' + ISNULL(cm.LastName, '') AS CandidateName,   
 Cm.FirstName,   
 cm.LastName,   
 Email,   
 CM.Home,   
 Cm.Fax,   
 CM.Mobile,   
 CM. WORK,   
 CM.WorkExt,   
 CM.Relocation
 FROM [dbo].CandidateMaster CM   
  
-- CREATE UNIQUE CLUSTERED INDEX [IX_ViewCandidateBasicSearch_New] ON [dbo].vw_CandidateBasicSearch_New (  
--CandidateID DESC  
--)  

GO

CREATE UNIQUE CLUSTERED INDEX [IX_ViewCandidateBasicSearch]
    ON [dbo].[vw_CandidateBasicSearch]([CandidateID] DESC);


GO

CREATE FULLTEXT INDEX ON [dbo].[vw_CandidateBasicSearch]
    ([CandidateName] LANGUAGE 1033, [FirstName] LANGUAGE 1033, [LastName] LANGUAGE 1033, [Email] LANGUAGE 1033, [Home] LANGUAGE 1033, [Fax] LANGUAGE 1033, [Mobile] LANGUAGE 1033, [WORK] LANGUAGE 1033, [WorkExt] LANGUAGE 1033)
    KEY INDEX [IX_ViewCandidateBasicSearch]
    ON [FTCandidateSearch];


GO

