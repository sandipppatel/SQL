CREATE PROCEDURE [Beta_Usp_Career_GetAll_CityAndState]
-- =============================================
-- Author		: Apeksha Patel
-- Create date	:02-Sep-2020
-- Description	: Get All Record of dbo.CityMaster or StateMaster
--Parameters	: Exec [Beta_Usp_Career_GetAll_CityAndState] 'newjersey'
---- =============================================

@search VARCHAR(100) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF OBJECT_ID('tempdb.dbo.#tempCityMaster') IS NOT NULL
                 BEGIN
                     DROP TABLE #tempCityMaster;
                 END;
             CREATE TABLE #tempCityMaster
             (NewCityName VARCHAR(100),--VARCHAR(30), --Changed by kunal
              CityName    VARCHAR(100),--VARCHAR(30), --changed by kunal
              CityID      INT,
              StateID     INT
             );
             INSERT INTO #tempCityMaster
                    SELECT NewCityName = LOWER(REPLACE(CityName, ' ', '')),
                           CityName = CityName,
                           CityID = CityID,
                           StateID = StateID
                    FROM CityMaster WITH (NOLOCK);
             --SELECT *
             --FROM #tempCityMaster;

             IF OBJECT_ID('tempdb.dbo.#tempStateMaster') IS NOT NULL
                 BEGIN
                     DROP TABLE #tempStateMaster;
                 END;
             CREATE TABLE #tempStateMaster
             (NewStateName VARCHAR(100),
              StateName    VARCHAR(100),
              StateID      INT
             );
             INSERT INTO #tempStateMaster
                    SELECT NewStateName = LOWER(REPLACE(StateName, ' ', '')),
                           StateName = StateName,
                           StateID = StateID
                    FROM StateMaster WITH (NOLOCK);
             --SELECT *
             --FROM #tempStateMaster;

             SELECT CONCAT('c-', CAST(CM.CityID AS VARCHAR(20))) AS ID,
                    CONCAT(cm.CityName, ' (', CM.CityName, ',', sm.StateShortName, ')') AS Name --New jer new jer, NJ
             FROM #tempCityMaster CM WITH (NOLOCK)
                  INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CM.StateID
             WHERE CM.NewCityName = @search --LIKE '%'+@search+'%'
             UNION ALL
             SELECT CONCAT('s-', CAST(StateID AS VARCHAR(20))) AS ID,
                    -- CONCAT(StateName, ' ', '(', StateShortName, ')') AS Name
                    StateName AS Name
             FROM #tempStateMaster WITH (NOLOCK)
             --INNER JOIN CountryMaster CTM WITH (NOLOCK) ON SM.CountryID = CTM.CountryID
             WHERE NewStateName = @search; -- LIKE '%'+@search+'%'

             DROP TABLE #tempCityMaster;
             DROP TABLE #tempStateMaster;

         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

