
CREATE PROCEDURE [Beta_Usp_Career_Get_SelectionForConfirm] 

/*
Author		:	Drashti patel
Created ON.	:	22nd March 2019
Description :	Beta_Usp_Career_Get_SelectionForConfirm
Parameter	:	exec [Beta_Usp_Career_Get_SelectionForConfirm] '111'
*/
 
@SelectionID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT SEL.CandidateID,
                    SEL.RequirementID,
                    SEL.PriorityID,
                    Sel.SelectionID,
                    SS.ActionID
             FROM SELECTION SEL WITH (NOLOCK)
                  LEFT JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = SEL.SelectionID
             WHERE SEL.SelectionID = @SelectionID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

