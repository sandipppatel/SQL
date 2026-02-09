CREATE PROCEDURE [Beta_usp_Get_Shortlisted] 

/*
Author		:	Drashti Patel
Created ON.	:	26th Nov 2018
Description    :	Get shortlisted master data 
Parameter	     :	exec [Beta_usp_Get_Shortlisted] 1,1,1 --Will provide you param soon   
*/

@CompanyID     TINYINT = 0,
@ShortlistedID INT     = 0,
@SelectionID   INT     = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@ShortlistedID <> 0)
                 BEGIN
                     SELECT SM.ShortlistedID,
                            SM.ShortlistedStatus,
                            SM.ShortlistedStatusComment,
                            SM.MultipleSelectionID,
                            MS.ActionTaken,
                            MS.ActionTakenDate,
                            MS.UserID,
                            MS.SelectionID,
                            S.CandidateID,
                            S.RequirementID
                     FROM [dbo].ShortlistedMaster SM WITH (NOLOCK)
                          INNER JOIN MultipleSelection MS WITH (NOLOCK) ON SM.MultipleSelectionID = MS.MultipleSelectionID
                          INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                     WHERE SM.ShortlistedID = @ShortlistedID
                           AND SM.CompanyID = @CompanyID;
                 END;
             ELSE
                 BEGIN
                     SELECT S.CandidateID,
                            S.RequirementID,
                            S.SelectionID
                     FROM Selection S WITH (NOLOCK)
                     WHERE S.SelectionID = @SelectionID
                           AND S.CompanyID = @CompanyID;
                 END;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

