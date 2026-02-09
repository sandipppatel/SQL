
 




CREATE VIEW [dbo].[vw_NoofCallByRecruiter]
AS
SELECT top 100 PERCENT 
       CCCT.RequirementID,
       RM.RequirementCode,
       CCCT.UserID,
       UM.DisplayUserName,
       COUNT(CONVERT(   DATE, CandidateCallConversationDate)) [No. of Calls Made],
       CONVERT( DATE, CandidateCallConversationDate) [Call Date]
FROM
     [CandidateCallConversationTxn] CCCT WITH (NOLOCK)
     JOIN
     UserMaster UM WITH (NOLOCK) ON
       CCCT.UserID = UM.UserID
     JOIN
     RequirementMaster RM WITH (NOLOCK) ON
       CCCT.RequirementID = RM.RequirementID
     JOIN
     CallConversation CC WITH (NOLOCK) ON
       CCCT.CallConversationID = CC.CallConversationID
WHERE
	YEAR(CCCT.CandidateCallConversationDate) = YEAR(GETDATE())
	--AND MONTH(CCCT.CandidateCallConversationDate) = MONTH(GETDATE())  
    AND 
	CC.TemplateID NOT IN
			(
                                     12, 19
			)
GROUP BY
         CCCT.RequirementID,
         RM.RequirementCode,
         CCCT.RequirementID,
         CCCT.UserID,
         UM.DisplayUserName,
         CONVERT(DATE, CandidateCallConversationDate)
ORDER BY
         CONVERT(DATE, CandidateCallConversationDate) DESC,
         CCCT.UserID;

GO

