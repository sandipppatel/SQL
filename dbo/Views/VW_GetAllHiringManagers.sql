CREATE VIEW [dbo].[VW_GetAllHiringManagers]
/*
Author		: Brijesh
Created On	: 12-March-2024
Description	: Returns all the hiring managers with training data


SrNo.          UpdatedBy                    UpdatedOn						Comment
1.				Brijesh						20/03/2024						Removed stuff in the select query since it being used in the leftjoin subquery
*/
AS
SELECT
    chm.ClientHiringManagerID,
    chm.ClientHiringManagerName,
    chm.ClientID,
    chm.DepartmentID,
    chm.Email,
    chm.Phone,
    COALESCE(REPLACE(trainingData.CompletedTrainingData, '&amp;', '&'), '') AS CompletedTrainingData
FROM
    ClientHiringManagerMaster chm
LEFT JOIN (
    SELECT
        HTT.ClientHiringManagerID,
        STUFF((
                SELECT ', ' + REPLACE(TTM.TrainingType, '&amp;', '&')
                FROM TrainingTypeMaster TTM
                INNER JOIN HiringManagerTrainingTxn HTTInner ON TTM.TrainingTypeMasterID = HTTInner.TrainingTypeMasterID
                WHERE HTTInner.ClientHiringManagerID = HTT.ClientHiringManagerID AND HTTInner.HasCompleted = 1
                FOR XML PATH('')
            ), 1, 2, ''
        ) AS CompletedTrainingData
    FROM
        HiringManagerTrainingTxn HTT
    WHERE
        HTT.HasCompleted = 1
    GROUP BY
        HTT.ClientHiringManagerID
) AS trainingData ON chm.ClientHiringManagerID = trainingData.ClientHiringManagerID
WHERE
    LEN(chm.Email + chm.ClientHiringManagerName) > 2;

GO

