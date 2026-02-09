CREATE PROCEDURE [Usp_ML_GetLAIDetail] 

/*
Author		: Sandip PAtel.
Updated On	: 13/Nov/2020
Description	: Get LAI Detail 
Parameters	: EXEC [dbo].[Usp_ML_GetLAIDetail]
*/

@ZipCode  VARCHAR(20)  = '',
@CityName VARCHAR(100) = ''
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @StateID INT= 0, @CityID INT= 0; 

             --Select  * from ZIPCodeMaster ZM WITH(NOLOCK) INNER JOIN CityMaster CM WITH(NOLOCK) ON CM.CityID = Zm.CityID
             --	   INNER JOIN StateMaster SM WITH(NOLOCK) ON SM.StateID = CM.Stateid
             --	   Where 
             --	   (((@StateName is null OR @StateName  = '') AND ZM.ZIPCode = @ZipCode ))
             --		  OR ((@StateName <> '' AND SM.StateName = @StateName and ZM.ZIPCode = @ZipCode))


             SELECT @StateID = SM.StateID,
                    @CityID = ZM.CityID
             FROM ZIPCodeMaster ZM WITH (NOLOCK)
                  INNER JOIN CityMaster CM WITH (NOLOCK) ON CM.CityID = Zm.CityID
                  INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CM.Stateid
             WHERE(((@CityName IS NULL
                     OR @CityName = '')
                    AND ZM.ZIPCode = @ZipCode))
                  OR ((@CityName <> ''
                       AND CM.CityName = @CityName
                       AND ZM.ZIPCode = @ZipCode));

 
             --etc State - 43
             DECLARE @APSE INT= 0;
             IF
             (
                 SELECT APSE
                 FROM LAIDisabilityState WITH (NOLOCK)
                 WHERE Stateid = @StateID
             ) = 'YES'
                 BEGIN
                     SELECT @APSE = COUNT(1)
                     FROM LAIDisabilityState WITH (NOLOCK)
                     WHERE APSE = 'YES';
                 END;
             ELSE
             IF
             (
                 SELECT APSE
                 FROM LAIDisabilityState WITH (NOLOCK)
                 WHERE Stateid = @StateID
             ) = 'NO'
                 BEGIN
                     SELECT @APSE = COUNT(1)
                     FROM LAIDisabilityState WITH (NOLOCK)
                     WHERE APSE = 'NO';
                 END;
    
 
             --DisabilityIN State - 43
             DECLARE @DisabilityIn INT= 0;
             IF
             (
                 SELECT DisabilityIn
                 FROM LAIDisabilityState WITH (NOLOCK)
                 WHERE Stateid = @StateID
             ) = 'YES'
                 BEGIN
                     SELECT @DisabilityIn = COUNT(1)
                     FROM LAIDisabilityState WITH (NOLOCK)
                     WHERE DisabilityIn = 'YES';
                 END;
             ELSE
             IF
             (
                 SELECT DisabilityIn
                 FROM LAIDisabilityState WITH (NOLOCK)
                 WHERE Stateid = @StateID
             ) = 'NO'
                 BEGIN
                     SELECT @DisabilityIn = COUNT(1)
                     FROM LAIDisabilityState WITH (NOLOCK)
                     WHERE DisabilityIn = 'NO';
                 END;

             ----- CESP, AutismPrev
             DECLARE @CESP INT= 0.0, @AutismPrev NUMERIC(8, 2)= 0.00;
             --Select @CESP = CAST(CESP as DECIMAL(5,2)), @AutismPrev = CAST(AutismPrev as DECIMAL(5,2)) from LAIDisabilityState WITH(NOLOCK) Where Stateid = @StateID 
             SELECT @CESP = CESP,
                    @AutismPrev = CAST(AutismPrev AS DECIMAL(5, 2))
             FROM LAIDisabilityState WITH (NOLOCK)
             WHERE Stateid = @StateID;
             SELECT @CESP = CASE
                                WHEN @CESP = 0
                                THEN 0
                                ELSE CASE
                                         WHEN(MAX(CESP) - MIN(CESP)) <= 0
                                         THEN 100
                                         ELSE CEILING((@CESP - MIN(CESP)) / (MAX(CESP) - MIN(CESP)) * 100)
                                     END
                            END
             FROM LAIDisabilityState WITH (NOLOCK);  



             ------------------------------
             -- LAI  START
             ------------------------------ 
             --Select * from LAIDisabilityState WITH(NOLOCK) where @StateID = StateID 
             --Select * from LAIDisabilityState WITH(NOLOCK) 
             --Select * from LAIOrganizationTxn WITH(NOLOCK) where StateID = 52
             ----University 1 - State 
             DECLARE @LAIOrgaTotalCount1 INT= 0, @LAIOrgMax1 INT= 0, @LAIOrgMin1 INT= 0, @UnivState INT= 0, @UnivCity INT= 0, @SchoolState INT= 0, @SchoolCity INT= 0, @CARFState INT= 0, @CARFCity INT= 0, @SPState INT= 0, @SPCity INT= 0;
             SELECT @LAIOrgMax1 = MAX(TotalCount),
                    @LAIOrgMin1 = MIN(TotalCount)
             FROM
             (
                 SELECT StateID,
                        COUNT(1) TotalCount
                 FROM LAIOrganizationTxn WITH (NOLOCK)
                 WHERE LAIOrganizationTypeID = 1
                 GROUP BY StateID --Order by 
             ) x;
             SELECT @LAIOrgaTotalCount1 = COUNT(1)
             FROM LAIOrganizationTxn WITH (NOLOCK)
             WHERE LAIOrganizationTypeID = 1
             GROUP BY StateID
             HAVING StateID = @StateID;

             ---University 1 - State & City
             DECLARE @LAIOrgaTotalCount1city INT= 0, @LAIOrgMax1City INT= 0, @LAIOrgMin1City INT= 0;
             IF EXISTS
             (
                 SELECT 1
                 FROM LAIOrganizationTxn WITH (NOLOCK)
                 WHERE LAIOrganizationTypeID = 1
                       AND StateID = @StateID
             )
                 BEGIN
                     SELECT @LAIOrgMax1City = MAX(TotalCount),
                            @LAIOrgMin1City = MIN(TotalCount)
                     FROM
                     (
                         SELECT StateID,
                                CityID,
                                COUNT(1) TotalCount
                         FROM LAIOrganizationTxn WITH (NOLOCK)
                         WHERE LAIOrganizationTypeID = 1
                               AND StateID = @StateID
                         GROUP BY StateID,
                                  CityID --Order by 
                     ) x;
                     SELECT @LAIOrgaTotalCount1city = COUNT(1)
                     FROM LAIOrganizationTxn WITH (NOLOCK)
                     WHERE LAIOrganizationTypeID = 1
                           AND StateID = @StateID
                           AND CityID = @CityID;
                 END;
             SELECT @UnivState = CASE
                                     WHEN @LAIOrgaTotalCount1 = 0
                                     THEN 0
                                     ELSE CASE
                                              WHEN(@LAIOrgMax1 - @LAIOrgMin1) <= 0
                                              THEN 100
                                              ELSE CEILING(CAST((@LAIOrgaTotalCount1 - @LAIOrgMin1) AS DECIMAL(5, 2)) / CAST((@LAIOrgMax1 - @LAIOrgMin1) AS DECIMAL(5, 2)) * 100)
                                          END
                                 END, 
                    -- , @LAIOrgaTotalCount1 as LAIOrgaTotalCount1, @LAIOrgMax1 as LAIOrgMax1, @LAIOrgMin1 as LAIOrgMin1
                    @UnivCity = CASE
                                    WHEN @LAIOrgaTotalCount1city = 0
                                    THEN 0
                                    ELSE CASE
                                             WHEN(@LAIOrgMax1City - @LAIOrgMin1City) <= 0
                                             THEN 100
                                             ELSE CEILING(CAST((@LAIOrgaTotalCount1city - @LAIOrgMin1City) AS  DECIMAL(5, 2)) / CAST((@LAIOrgMax1City - @LAIOrgMin1City) AS DECIMAL(5, 2)) * 100)
                                         END
                                END; 
             --, @LAIOrgaTotalCount1city as LAIOrgaTotalCount1city, @LAIOrgMax1City as LAIOrgMax1City, @LAIOrgMin1City as LAIOrgMin1City
             ----School = 2
             DECLARE @LAIOrgaTotalCount2 INT= 0, @LAIOrgMax2 INT= 0, @LAIOrgMin2 INT= 0;
             SELECT @LAIOrgMax2 = MAX(TotalCount),
                    @LAIOrgMin2 = MIN(TotalCount)
             FROM
             (
                 SELECT StateID,
                        COUNT(1) TotalCount
                 FROM LAIOrganizationTxn WITH (NOLOCK)
                 WHERE LAIOrganizationTypeID = 2
                 GROUP BY StateID --Order by 
             ) x;
             SELECT @LAIOrgaTotalCount2 = COUNT(1)
             FROM LAIOrganizationTxn WITH (NOLOCK)
             WHERE LAIOrganizationTypeID = 2
             GROUP BY StateID
             HAVING StateID = @StateID;


             ---School 2 - State & City
             DECLARE @LAIOrgaTotalCount2city INT= 0, @LAIOrgMax2City INT= 0, @LAIOrgMin2City INT= 0;
             IF EXISTS
             (
                 SELECT 1
                 FROM LAIOrganizationTxn WITH (NOLOCK)
                 WHERE LAIOrganizationTypeID = 2
                       AND StateID = @StateID
             )
                 BEGIN
                     SELECT @LAIOrgMax2City = MAX(TotalCount),
                            @LAIOrgMin2City = MIN(TotalCount)
                     FROM
                     (
                         SELECT StateID,
                                CityID,
                                COUNT(2) TotalCount
                         FROM LAIOrganizationTxn WITH (NOLOCK)
                         WHERE LAIOrganizationTypeID = 2
                               AND StateID = @StateID
                         GROUP BY StateID,
                                  CityID --Order by 
                     ) x;
                     SELECT @LAIOrgaTotalCount2city = COUNT(2)
                     FROM LAIOrganizationTxn WITH (NOLOCK)
                     WHERE LAIOrganizationTypeID = 2
                           AND StateID = @StateID
                           AND CityID = @CityID;
                 END;
             SELECT @SchoolState = CASE
                                       WHEN @LAIOrgaTotalCount2 = 0
                                       THEN 0
                                       ELSE CASE
                                                WHEN(@LAIOrgMax2 - @LAIOrgMin2) <= 0
                                                THEN 100
                                                ELSE CEILING(CAST((@LAIOrgaTotalCount2 - @LAIOrgMin2) AS DECIMAL(5, 2)) / CAST((@LAIOrgMax2 - @LAIOrgMin2) AS DECIMAL(5, 2)) * 100)
                                            END
                                   END, 
                    --, @LAIOrgaTotalCount2 as LAIOrgaTotalCount2, @LAIOrgMax2 as LAIOrgMax2, @LAIOrgMin2 as LAIOrgMin2
                    @SchoolCity = CASE
                                      WHEN @LAIOrgaTotalCount2city = 0
                                      THEN 0
                                      ELSE CASE
                                               WHEN(@LAIOrgMax2City - @LAIOrgMin2City) <= 0
                                               THEN 100
                                               ELSE CEILING(CAST((@LAIOrgaTotalCount2city - @LAIOrgMin2City) AS  DECIMAL(5, 2)) / CAST((@LAIOrgMax2City - @LAIOrgMin2City) AS DECIMAL(5, 2)) * 100)
                                           END
                                  END; 
             --, @LAIOrgaTotalCount2city as LAIOrgaTotalCount2city, @LAIOrgMax2City as LAIOrgMax2City, @LAIOrgMin2City as LAIOrgMin2City
             ----CARF = 3
             DECLARE @LAIOrgaTotalCount3 INT= 0, @LAIOrgMax3 INT= 0, @LAIOrgMin3 INT= 0;
             SELECT @LAIOrgMax3 = MAX(TotalCount),
                    @LAIOrgMin3 = MIN(TotalCount)
             FROM
             (
                 SELECT StateID,
                        COUNT(1) TotalCount
                 FROM LAIOrganizationTxn WITH (NOLOCK)
                 WHERE LAIOrganizationTypeID = 3
                 GROUP BY StateID --Order by 
             ) x;
             SELECT @LAIOrgaTotalCount3 = COUNT(1)
             FROM LAIOrganizationTxn WITH (NOLOCK)
             WHERE LAIOrganizationTypeID = 3
             GROUP BY StateID
             HAVING StateID = @StateID;


             ---CARF 3 - State & City
             DECLARE @LAIOrgaTotalCount3city INT= 0, @LAIOrgMax3City INT= 0, @LAIOrgMin3City INT= 0;
             IF EXISTS
             (
                 SELECT 1
                 FROM LAIOrganizationTxn WITH (NOLOCK)
                 WHERE LAIOrganizationTypeID = 3
                       AND StateID = @StateID
             )
                 BEGIN
                     SELECT @LAIOrgMax3City = MAX(TotalCount),
                            @LAIOrgMin3City = MIN(TotalCount)
                     FROM
                     (
                         SELECT StateID,
                                CityID,
                                COUNT(3) TotalCount
                         FROM LAIOrganizationTxn WITH (NOLOCK)
                         WHERE LAIOrganizationTypeID = 3
                               AND StateID = @StateID
                         GROUP BY StateID,
                                  CityID --Order by 
                     ) x;
                     SELECT @LAIOrgaTotalCount3city = COUNT(3)
                     FROM LAIOrganizationTxn WITH (NOLOCK)
                     WHERE LAIOrganizationTypeID = 3
                           AND StateID = @StateID
                           AND CityID = @CityID;
                 END;
             SELECT @CARFState = CASE
                                     WHEN @LAIOrgaTotalCount3 = 0
                                     THEN 0
                                     ELSE CASE
                                              WHEN(@LAIOrgMax3 - @LAIOrgMin3) <= 0
                                              THEN 100
                                              ELSE CEILING(CAST((@LAIOrgaTotalCount3 - @LAIOrgMin3) AS DECIMAL(5, 2)) / CAST((@LAIOrgMax3 - @LAIOrgMin3) AS DECIMAL(5, 2)) * 100)
                                          END
                                 END, 
                    --, @LAIOrgaTotalCount3 as LAIOrgaTotalCount3, @LAIOrgMax3 as LAIOrgMax3, @LAIOrgMin3 as LAIOrgMin3
                    @CARFCity = CASE
                                    WHEN @LAIOrgaTotalCount3city = 0
                                    THEN 0
                                    ELSE CASE
                                             WHEN(@LAIOrgMax3City - @LAIOrgMin3City) <= 0
                                             THEN 100
                                             ELSE CEILING(CAST((@LAIOrgaTotalCount3city - @LAIOrgMin3City) AS  DECIMAL(5, 2)) / CAST((@LAIOrgMax3City - @LAIOrgMin3City) AS DECIMAL(5, 2)) * 100)
                                         END
                                END; 
             --, @LAIOrgaTotalCount3city as LAIOrgaTotalCount3city, @LAIOrgMax3City as LAIOrgMax3City, @LAIOrgMin3City as LAIOrgMin3City
             ----SupportProvider = 4
             DECLARE @LAIOrgaTotalCount4 INT= 0, @LAIOrgMax4 INT= 0, @LAIOrgMin4 INT= 0, @LAIOrgaTotalCount4city INT= 0, @LAIOrgMax4City INT= 0, @LAIOrgMin4City INT= 0;
             IF EXISTS
             (
                 SELECT 1
                 FROM LAIOrganizationTxn WITH (NOLOCK)
                 WHERE LAIOrganizationTypeID = 4
             )
                 BEGIN
                     SELECT @LAIOrgMax4 = MAX(TotalCount),
                            @LAIOrgMin4 = MIN(TotalCount)
                     FROM
                     (
                         SELECT StateID,
                                COUNT(1) TotalCount
                         FROM LAIOrganizationTxn WITH (NOLOCK)
                         WHERE LAIOrganizationTypeID = 4
                         GROUP BY StateID --Order by 
                     ) x;
                     SELECT @LAIOrgaTotalCount4 = COUNT(1)
                     FROM LAIOrganizationTxn WITH (NOLOCK)
                     WHERE LAIOrganizationTypeID = 4
                     GROUP BY StateID
                     HAVING StateID = @StateID;
                 END;

             ---SupportProvider 4 - State & City
             IF EXISTS
             (
                 SELECT 1
                 FROM LAIOrganizationTxn WITH (NOLOCK)
                 WHERE LAIOrganizationTypeID = 4
                       AND StateID = @StateID
             )
                 BEGIN
                     SELECT @LAIOrgMax4City = MAX(TotalCount),
                            @LAIOrgMin4City = MIN(TotalCount)
                     FROM
                     (
                         SELECT StateID,
                                CityID,
                                COUNT(4) TotalCount
                         FROM LAIOrganizationTxn WITH (NOLOCK)
                         WHERE LAIOrganizationTypeID = 4
                               AND StateID = @StateID
                         GROUP BY StateID,
                                  CityID --Order by 
                     ) x;
                     SELECT @LAIOrgaTotalCount4city = COUNT(4)
                     FROM LAIOrganizationTxn WITH (NOLOCK)
                     WHERE LAIOrganizationTypeID = 4
                           AND StateID = @StateID
                           AND CityID = @CityID;
                 END;
             SELECT @SPState = CASE
                                   WHEN @LAIOrgaTotalCount4 = 0
                                   THEN 0
                                   ELSE CASE
                                            WHEN(@LAIOrgMax4 - @LAIOrgMin4) <= 0
                                            THEN 100
                                            ELSE CEILING(CAST((@LAIOrgaTotalCount4 - @LAIOrgMin4) AS DECIMAL(5, 2)) / CAST((@LAIOrgMax4 - @LAIOrgMin4) AS DECIMAL(5, 2)) * 100)
                                        END
                               END, 
                    --, @LAIOrgaTotalCount4 as LAIOrgaTotalCount4, @LAIOrgMax4 as LAIOrgMax4, @LAIOrgMin4 as LAIOrgMin4
                    @SPCity = CASE
                                  WHEN @LAIOrgaTotalCount4city = 0
                                  THEN 0
                                  ELSE CASE
                                           WHEN(@LAIOrgMax4City - @LAIOrgMin4City) <= 0
                                           THEN 100
                                           ELSE CEILING(CAST((@LAIOrgaTotalCount4city - @LAIOrgMin4City) AS  DECIMAL(5, 2)) / CAST((@LAIOrgMax4City - @LAIOrgMin4City) AS DECIMAL(5, 2)) * 100)
                                       END
                              END; 
             --, @LAIOrgaTotalCount4city as LAIOrgaTotalCount4city, @LAIOrgMax4City as LAIOrgMax4City, @LAIOrgMin4City as LAIOrgMin4City
             -----------------------
             ----- LAI End 
             -----------------------
             DECLARE @TotalJobinState INT= 0, @TotalJobinCity INT= 0;
             SELECT @TotalJobinState = COUNT(1)
             FROM RequirementMaster RM WITH (NOLOCK)
                  INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                  INNER JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID
             WHERE AD.StateID = @StateID; --and AD.CityID = @CityID

             SELECT @TotalJobinCity = COUNT(1)
             FROM RequirementMaster RM WITH (NOLOCK)
                  INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                  INNER JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID
             WHERE AD.CityID = @CityID;

             --Select Count(1) from RequirementStatusTxn RS WITH(NOLOCK) 
             --    INNER JOIN RequirementLocation RL WITH(NOLOCK)  ON RS.RequirementID = RL.RequirementID
             --    INNER JOIN Beta_vw_AddressDetail AD WITH(NOLOCK) ON AD.AddressID = RL.AddressID
             --Where StatusID in (1) and AD.StateID = @StateID --and AD.CityID = @CityID
             --Select Count(1) from RequirementStatusTxn RS WITH(NOLOCK) 
             --    INNER JOIN RequirementLocation RL WITH(NOLOCK)  ON RS.RequirementID = RL.RequirementID
             --    INNER JOIN Beta_vw_AddressDetail AD WITH(NOLOCK) ON AD.AddressID = RL.AddressID
             --Where StatusID in (1) AND  AD.CityID = @CityID
             --------------------------------------------------------------------------------------------------------
             DECLARE @CityManunalScoreing INT= 0;
             SELECT @CityManunalScoreing = ManualScoring
             FROM LAIManualScoring
             WHERE CityID = @CityID;
             SELECT TOP 1 @StateID AS StateID,
                          @CityID AS CityID,
                          CAST(CAST(@APSE AS DECIMAL(5, 2)) / COUNT(1) AS DECIMAL(5, 2)) * 100 AS APSE1,
                          CAST(CAST(@DisabilityIn AS DECIMAL(5, 2)) / COUNT(1) AS DECIMAL(5, 2)) * 100 AS DisabilityIn1,
                          @CESP AS CESP1,
                          @AutismPrev AS AutismPrev1,
                          @UnivState AS UnivState,
                          @UnivCity AS UnivCity,
                          @SchoolState AS SchoolState,
                          @SchoolCity AS SchoolCity,
                          @CARFState AS CARFState,
                          @CARFCity AS CARFCity,
                          @SPState AS SPState,
                          @SPCity AS SPCity,
                          CASE
                              WHEN @TotalJobinCity = 0
                              THEN 0
                              ELSE @TotalJobinCity / @TotalJobinState
                          END PositionInSA,
                          @CityManunalScoreing AS ManunalScoreing
             FROM LAIDisabilityState WITH (NOLOCK);
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

