CREATE PROCEDURE [dbo].[Beta_usp_Report_User_Performance_V2]  
/*  
Author: Kruti Tur  
Created On : 26-09-2022  
Decription : Summary Report of TR Performance detials with multiple users. (FOR EXE: ONE USER (TR/TL) CAN SUBMITE A CANDIDATE ON SUBMISSION STAGE THEN THIS CANDIDATE IS MOVED ANY STAGES BY ANOTHER USER. BUT IN THIS REPORT THIS CANDIDATE IS CONSIDERED FOR 
 
SUBMITTED USER ONLY AFTER SUBMISSION STAGES.)  
Parameters : Exec Beta_usp_Report_User_Performance_v2 1, 20, 1, '2021-01-01' ,'2021-12-31', null, 1, 55,1  
History Changes :  
SRNo  Changed Date   Changed By		Description  
1   09/09/2022		Sandip Patel	Update the Decimal value for GP Percentages.  
2   07/06/2024		Srishti Gaur	Added Check for StatusId CABID:10493  
3   28/10/2024		Srishti Gaur	CABID:10784  
4   23 May 2025     Sunil Jadhav    Remove Inactive Team Lead data as per Request form Sudip Gupte and Shilpa Ji  
DECLARE  
Updated : Country ID added by Nipul on 03/23/2023 - CAB # 8916  
DECLARE  
*/  
  @PageNo    INT            = 1,  
  @PageSize  INT            = 20,  
  @Active    BIT            = 1,  
  @StartDate DATETIME       = NULL ,  ---- '2025-05-01',--'2025-04-23',   -- '2023-03-07',  
  @EndDate   DATETIME       = NULL ,  ---- '2025-05-15',--'2025-04-23', -- '2023-03-07',  
  @UserIDs   VARCHAR(500)   = NULL ,  ---- '2165',--'2226,1954,2163,2003,2237,1717,1281,1694,1945,2217,2240,1844,1889,30,2220,1851,2030,2225,2188,2243,2250,1877,376,12468,2169,1054,2129,2214,1240,1724,2165,1508,2138,2210,1491,267,1451,308,1202,1443,1385,1438,2246,2248,2245,2201,1329,1902,2200,1462,2235,2244,1531,2251,1599,2100,1461,2234,2155,94',
  @CompanyID tinyint		= 1,
  @LogInUserID int			= 0,
  @CountryID int			= 1  
AS  
  BEGIN  
    BEGIN try  
      SET TRANSACTION isolation level READ uncommitted;  
      set nocount ON;  
      if @UserIDs IS NULL  
      OR  
      @UserIDs=''  
         BEGIN  
           SET @UserIDs = @LogInUserID  
         END  
      IF (@CountryID = 0)  
         BEGIN  
           SET @CountryID = NULL  
         END  
      --PRINT @CountryID  

      IF object_id('tempdb..#Users') IS NOT NULL  
      BEGIN  
        DROP TABLE #users  
      END  
  
      CREATE TABLE #users  
                   (userid int  
       )  
      INSERT INTO #users  
                  (userid  
                  )  
      SELECT data  
		   FROM  [dbo].[Split]( @UserIDs,',') x
				INNER JOIN  UserCompanyTxn uct WITH (nolock) on uct.UserID = x.data
		   Where uct.CompanyID = @CompanyID  
		   OPTION(maxrecursion 0)  
  
  
      DECLARE @Inhouse         int =0  
      DECLARE @InHouseClientID int=110  
        
   SELECT  @Inhouse=um.permissionid  
      FROM   permission p WITH(nolock)  
      INNER JOIN userpermission um WITH(nolock) ON um.permissionid=p.permissionid  
      WHERE permissiondescription='HumanResource-IsInHouseAccess'  
       AND  um.userid=@LogInUserID  
  
      IF @PageSize IS NULL  
         BEGIN  
           SET @PageSize = 10;  
         end;  
  
      declare @firstRecord int;  
        set @firstRecord = (@pageNo - 1) * @pageSize;  
  
      if @StartDate IS NULL  
          BEGIN  
            SET @StartDate = dateadd(dd, 0, datediff(dd, 365, getdate()));  
          end;  
      if @EndDate IS NULL  
          BEGIN  
            SET @EndDate = getdate();  
          end  
   
      IF object_id('tempdb..#GPMTable') IS NOT NULL  
          BEGIN  
            DROP TABLE #gpmtable  
          END  
  
      IF object_id('tempdb..#GPTable') IS NOT NULL  
          BEGIN  
            DROP TABLE #gptable  
          END  
  
      IF object_id('tempdb..#tblUsers') IS NOT NULL  
         BEGIN  
           DROP TABLE #tblusers  
         END  
      ----ALTER TABLE #tblUsers  
  
      CREATE TABLE #tblusers  
                   ( userid   int,  
                     parentuserid int  
                   )  
  
      DECLARE @TBLUSER TABLE  
                             ( userid   int,  
                               parentuserid int  
                             ) ;  
        
  
      with selects AS  
      (  
             SELECT d.userid,  
                    d.parentuserid AS parentuserid  
             FROM   userreportauthority d WITH(nolock)  
             WHERE  d.userid IN  
                    (SELECT userid FROM   #users)  
             UNION ALL  
             SELECT     t.userid,  
                        t.parentuserid  
                   FROM       userreportauthority t WITH(nolock)  
                 INNER JOIN selects s  ON  t.parentuserid = s.userid  
      )  
      INSERT INTO #tblusers  
                  (userid,  
                   parentuserid  
                  )  
  
      SELECT userid,  
             isnull(parentuserid,userid)  
      FROM   selects ;  
        
      with zz AS  (  
                 SELECT     t.userid,  
                            t.parentuserid  
                 FROM       #tblusers t  
                   INNER JOIN usermaster um WITH(nolock) ON  um.userid = t.userid 
				   INNER JOIN UserCompanyTxn UCT WITH(nolock) ON UM.UserID=UCT.UserID
                   WHERE  um.isactive = 1  
				    AND UCT.CompanyID=@CompanyID
				    
  
                 UNION  
                 SELECT     t.userid,  
                            t.parentuserid  
                 FROM #tblusers t  
                 INNER JOIN useractiveto um WITH(nolock)  ON um.userid = t.userid  
				 INNER JOIN UserCompanyTxn UCT WITH(nolock) ON UM.UserID=UCT.UserID
                   WHERE  @Active = 0  
                     AND  um.useractivetodate BETWEEN @StartDate AND @EndDate 
					 AND UCT.CompanyID=@CompanyID
					 ) 
					 
  
      INSERT INTO @tblUser  
                  (  userid,  
                     parentuserid  
                  )  
                   SELECT userid,  
                          parentuserid  
                   FROM   zz  
  
      --Select * from   @tblUser  
      --Select * from   #Users  
      --user goal  
  
      DECLARE @WEEKS TABLE (dates datetime,  
                            thedayname varchar(20),  
                            dayofwknum int  
                           )  
      DECLARE @DATEWISEGOALS TABLE  ( userid         int,  
                                      submissiongoal decimal(18,8) ,  
                                      hiresgoal      decimal(18,8),  
                                      interviewgoal  decimal(18,8),  
                                      gpgoal         decimal(18,8)  
                                   )  
      DECLARE @DATEWISEGOALSTMP TABLE ( userid         int,  
                                        submissiongoal decimal(18,8) ,  
                                        hiresgoal      decimal(18,8),  
                                        interviewgoal  decimal(18,8),  
                                        gpgoal         decimal(18,8),  
                                        goalstartdate  datetime,  
                                        goalenddate    datetime  
                                      )  
      DECLARE @vl decimal(5,2) = 0.00  
      SELECT @vl = dbo.udf_getworkdaysremoveweekend(@StartDate, @EndDate);  
        
      ------------------------- New Logic  
      ; with aaa AS ( SELECT *,  
                    CASE  
                           WHEN goalduration = 3 THEN 20.00  
                           WHEN goalduration = 2 THEN (20.00/4.00)  
                           WHEN goalduration = 1 THEN 1.0  
                     END  vl,  
                    @StartDate AS startdate,  
                      CASE  
                           WHEN @StartDate > goalstartdate THEN @StartDate  
                           WHEN @StartDate <= goalstartdate THEN goalstartdate  
                       END sdt,  
                    CASE  
                           WHEN @EndDate > goalenddate THEN goalenddate  
                           WHEN @EndDate <= goalenddate THEN @EndDate  
                    END edt,  
                    [dbo].[udf_GetGoalDays] ( @vl, goalstartdate, (  
                    CASE  
                           WHEN @StartDate > goalstartdate THEN @StartDate  
                           WHEN @StartDate <= goalstartdate THEN goalstartdate  
                    END), (  
                    CASE  
                           WHEN @EndDate > goalenddate THEN goalenddate  
                           WHEN @EndDate <= goalenddate THEN @EndDate  
                    END) ) AS dd  
             FROM   userperformancegoals  
WHERE  ( ( @EndDate BETWEEN goalstartdate AND    goalenddate  OR @StartDate BETWEEN goalstartdate AND   goalenddate)  
                    OR (goalstartdate BETWEEN @StartDate AND    @EndDate OR goalenddate BETWEEN @StartDate AND    @EndDate) )  
             AND    EXISTS( SELECT 1 FROM   #tblusers t  WHERE  t.userid = userperformancegoals.userid) ) ,cte1 AS  
                   (   SELECT userid, ((submissiongoal /(  CASE WHEN vl<= 0 THEN 1.00 ELSE vl  END)) * dd) AS submissiongoal,  
                    ((interviewgoal /(  CASE WHEN vl<= 0 THEN 1.00 ELSE vl  END)) * dd) AS interviewgoal,  
                    ((startgoal /(  CASE WHEN vl<= 0 THEN 1.00  ELSE vl END)) * dd) AS startgoal,  
                    ((gpgoal /(  CASE WHEN vl<= 0 THEN 1.00  ELSE vl END)) * dd) AS gpgoal,  
                    goalstartdate,  
                    goalenddate  
              FROM   aaa )  
      INSERT INTO @DateWiseGoals (  userid,  
                                    submissiongoal,  
                                    interviewgoal,  
                                    hiresgoal,  
                                    gpgoal  
                                     )  
      SELECT   userid ,  
               sum(submissiongoal) AS submissiongoal,  
               sum(interviewgoal)  AS interviewgoal,  
               sum(startgoal)      AS startgoal,  
               sum(gpgoal)         AS gpgoal  
      FROM     cte1  
      GROUP BY userid  
      ORDER BY userid  
  
  



  
      SELECT  submissionuser.userid ,  
                      rm.requirementid ,  
                      users.parentuserid ,  
                      e.billrate ,  
                      e.payrate ,  
                      e.employmentstartdate ,  
                      employmentenddate = isnull(enddate.eedate,om.offeracceptedenddate) ,  
  
                      CASE WHEN e.payratetypeid=5 THEN e.billrate/1896  
                           WHEN e.payratetypeid=4 THEN e.billrate/158  
                           WHEN e.payratetypeid=3 THEN e.billrate/79  
                           WHEN e.payratetypeid=2 THEN e.billrate/39.50  
                      ELSE e.billrate  
                      END AS newbillrate ,  
  
                      CASE  WHEN e.payratetypeid=5 THEN e.payrate/1896  
                            WHEN e.payratetypeid=4 THEN e.payrate/158  
                            WHEN e.payratetypeid=3 THEN e.payrate/79  
                            WHEN e.payratetypeid=2 THEN e.payrate/39.50  
                      ELSE e.payrate  
                      END AS newpayrate ,  
  
                      totalclientdisc=isnull(cd.totalclientdisc,0.0239) ,  
                      payratefees= CASE WHEN ctm.contracttypeid=2 THEN 1 ELSE 1.17 END ,  
                      country.countryname AS [Country]  
  
      INTO     #gpmtable  
      FROM   singleselection ss WITH (nolock)  
      INNER JOIN multipleselection ms WITH (nolock) ON ms.selectionid = ss.selectionid  
      INNER JOIN offeracceptedtxn oat WITH (nolock) ON oat.multipleselectionid = ms.multipleselectionid  
      INNER JOIN offeracceptedmaster om WITH (nolock) ON om.offeracceptedid = oat.offeracceptedid  
      INNER JOIN contracttypemaster ctm WITH (nolock) ON ctm.contracttypeid= om.contracttypeid  
      LEFT JOIN  employmentofferacceptedtxn eoat WITH (nolock) ON eoat.offeracceptedtxnid = oat.offeracceptedtxnid  
      LEFT JOIN  employmentprojectstatusdetail epsd WITH (nolock) ON epsd.employmentoatxnid = eoat.employmentoatxnid  
      LEFT JOIN  employmentprojectstatusmaster epsm WITH (nolock) ON epsd.employmentprojectstatusmasterid = epsm.employmentprojectstatusmasterid  
      INNER JOIN employment e WITH(nolock) ON e.employmentoatxnid = eoat.employmentoatxnid  
      INNER JOIN selection s WITH (nolock) ON ss.selectionid = s.selectionid  
      INNER JOIN requirementmaster rm WITH (nolock)  ON rm.requirementid = s.requirementid  
      INNER JOIN candidatemaster cm WITH (nolock)  ON cm.candidateid = s.candidateid  
      INNER JOIN   (  SELECT  um.userid ,  
                              um.displayusername ,  
                              selectionid  
                      FROM multipleselection ms WITH (nolock)  
                      INNER JOIN usermaster um WITH (nolock) ON   ms.userid = um.userid ---------and RoleID in (8,14)  Commented by Sandip, It is not required for getting User on submission.  
                      WHERE   ms.actiontaken = 3 ) submissionuser  ON  submissionuser.selectionid = s.selectionid  
      INNER JOIN requirementusertxn rut WITH (nolock) ON rut.requirementid = rm.requirementid  
      INNER JOIN clientmaster clm WITH (nolock) ON Clm.clientid = rm.clientid  
      INNER JOIN jobtitlemaster jtm WITH (nolock)  ON  jtm.jobtitleid = rm.jobtitleid  
      INNER JOIN @tblUser users ON  users.userid=submissionuser.userid  
      LEFT JOIN ( SELECT   clientid ,  
                            sum( CASE  WHEN discountpercentage >= 1 THEN discountpercentage / 100  
                                      ELSE discountpercentage  
                                        END) AS totalclientdisc  
                               FROM     clientdiscount cd WITH (nolock)  
                               WHERE    cd.discounttypeid=4  
                               GROUP BY clientid ) cd  ON   cd.clientid = rm.clientid  
      LEFT OUTER JOIN requirementrate rr WITH (nolock) ON    rr.requirementid = rm.requirementid  
      LEFT OUTER JOIN ( SELECT employmentoatxnid ,  
                                employmentexpectedenddate AS eedate  
                             FROM   employmentend ed WITH(nolock)  
                             WHERE  modifieddate = ( SELECT   max(ed1.modifieddate)  
                                                 FROM  employmentend ed1 WITH(nolock)  
                                                 WHERE   ed.employmentoatxnid = ed1.employmentoatxnid  
                                                 GROUP BY ed1.employmentoatxnid) ) enddate ON enddate.employmentoatxnid = eoat.employmentoatxnid  
      INNER JOIN countrymaster country WITH(nolock) ON country.countryid = rm.countryid -- Added by Nipul P. on 03/17/2023  
      WHERE ((  @Inhouse>0 AND  1=1) OR( @Inhouse=0  AND  ( rm.clientid<>@InHouseClientID  
             OR ( rm.requirementid IN ( ( SELECT requirementid  
                                           FROM  requirementassigntxn a  
                                           WHERE a.requirementid = rm.requirementid AND a.userid = @LogInUserID AND a.isrequirementassignedactive=1)  
                                      UNION    
              SELECT requirementid  
                                           FROM  requirementusertxn a  
                                           WHERE a.requirementid = rm.requirementid AND    a.teamlead= @LogInUserID  
                                      UNION   
               SELECT requirementid  
                                             FROM   requirementusertxn a  
                                             WHERE  a.requirementid = rm.requirementid  
                                             AND    a.accountmanager= @LogInUserID) ))))  
               AND ss.companyid=@CompanyID  
               AND ss.actionid = 7    --Offer Accepted Stage  
               AND om.hiringstatusid=2--Hired  
               AND isnull(e.employmentstartdate,om.offeracceptedstartdate) >= @StartDate  
               AND isnull(e.employmentstartdate,om.offeracceptedstartdate) < dateadd(day, 1, @EndDate)  
               AND om.offeracceptedstartdate <= getdate()  
               AND (( epsm.employmentprojectstatusmasterid IN (6,8)  
                      AND  datediff(dd, om.offeracceptedstartdate, om.offeracceptedenddate) >= 30) --For Terminate/resignation should complete 30 days  
                      OR (epsm.employmentprojectstatusmasterid NOT IN (6,8) OR epsm.employmentprojectstatusmasterid IS NULL ))  
               AND ((@CountryID IS NULL AND 1=1) OR (@CountryID IS NOT NULL AND RM.CountryID IN (@CountryID))) -- Added by Nipul P. on 03/17/2023  
                
     --Select * from #GPMTable  
  
               SELECT userid,  
                     grossprofit = sum((CONVERT(decimal(10,2), dbo.applymarkuponrate(requirementid,newbillrate)-(newpayrate * payratefees))))  
               INTO   #gptable  
               FROM   #gpmtable  
               WHERE    ( userid IN (SELECT userid FROM @tblUser) )  
               GROUP BY userid  
               --Select * from #GPMTable  
  
               DECLARE @DaysDiff int= 0;  
               set @DaysDiff = datediff(day, @StartDate, @EndDate);   
   ;WITH recs AS (   
      SELECT DISTINCT um.userid,  
                   um.displayusername,  
                   submission =        submission.counts,  
                   requestedreview =   requestedreview.counts, --CABID:10784  
                   submissioncomment = submissioncomment.counts,  
                   shortlisted =       shortlisted.counts,  
                   interview =         interview.counts,  
                   hires =             placement.counts,  
                   calls =             calls.counts,  
                   voicecalls=         voicecalls.counts,  
                   emails =            emails.counts,  
                   -- AssignRequirement = AssignReq.Counts,  
                   actualrequirementassign = reqassign.counts ,  
                   --GOAL -- Updated -- 23-6-2020-Sweta Rana  
                   --uPDATED  ON : 27-7-2020  
                   submissiongoal = cast(usergoal.totalsubmissiongoals AS decimal(18,2)) ,  
                   interviewgoal = cast(usergoal.totalinterviewgoals AS   decimal(18,2)),  
                   hiresgoal= cast (usergoal.totalhiresgoals AS           decimal(18,2)),  
                   submissiontargetachieved =  
                                CASE WHEN submission.counts IS NULL OR  submission.counts <= 0 THEN 0  
                                      ELSE CONVERT(decimal(9,2),(cast( submission.counts AS decimal(18,8))/(  
                                CASE WHEN usergoal.totalsubmissiongoals<=0 THEN 1.0  
                                     ELSE cast(usergoal.totalsubmissiongoals AS decimal(18,8))  
                                     END )*100)) -- changed by sweta divide by zero error encoured  
                                END,  
                   interviewtargetachieved=  
                                CASE WHEN interview.counts IS NULL  OR   interview.counts <=0 THEN 0  
                                      ELSE CONVERT(decimal(9,2),(cast( interview.counts AS decimal(18,8))/ (  
                                CASE  WHEN usergoal.totalinterviewgoals<=0 THEN 1.0  
                                      ELSE cast(usergoal.totalinterviewgoals AS decimal(18,8))  
                                      END )*100)) -- changed by sweta divide by zero error encoured  
                                 END,  
                   hirestargetachieved=  
                            CASE WHEN placement.counts IS NULL OR placement.counts <=0 THEN 0  
                                   ELSE CONVERT(decimal(9,2),(cast( placement.counts AS decimal(18,8))/(  
                            CASE WHEN usergoal.totalhiresgoals<=0 THEN 1.0  
                                 ELSE cast(usergoal.totalhiresgoals AS decimal(18,8))  
                                 END )*100)) -- changed by sweta divide by zero error encoured  
                            END,  
                   grossprofitgoal= CONVERT(decimal(9,2), isnull(usergoal.totalgpgoal,0)),  
                   grossprofit = CONVERT(   decimal(9,2),isnull(gp.grossprofit,0)) ,  
                   grossprofittargetachieved =  
                             CASE WHEN grossprofit IS NULL OR grossprofit <=0 THEN 0  
                                   ELSE CONVERT(decimal(9,2),(cast( grossprofit AS decimal(9,2))/(  
                             CASE  WHEN usergoal.totalgpgoal<=0 THEN 1.0  
                                   ELSE cast(usergoal.totalgpgoal AS decimal(9,2))  
    END )*100)) -- changed by sweta divide by zero error encoured  
                              END,  
                   dateofjoining = useractivefromdate,  
                   lm.locationname,  
                   teamlead =  parentreportinguser.displayusername,  
                   count(0) OVER() AS totalcount,  
                   userattendance= CASE WHEN @DaysDiff=0 THEN  
                                            CASE WHEN EXISTS ( SELECT 1  
                                                  FROM userattendance  
                                                  WHERE userid=um.userid  
                                                    AND cast(intime AS date) = cast(@StartDate AS date))   
                     THEN 1 ELSE 0  END  
                                   ELSE 0  
                                   END,  
                   daysdiff=  @DaysDiff ,  
                   userrole=  userroles.rolename ,  
                   parentrole=parentroles.rolename ,  
                   requirementsattended = (  
                              SELECT count(DISTINCT rm.requirementid)  
                                 FROM requirementmaster rm WITH(nolock)  
                                  INNER JOIN requirementdates rd WITH (nolock) ON rd.requirementid=rm.requirementid  
                                  INNER JOIN requirementassigntxn rat WITH (nolock) ON  rat.requirementid=rm.requirementid  
                                  INNER JOIN dbo.selection AS s WITH (nolock) ON  s.requirementid=rm.requirementid AND s.requirementid=rat.requirementid  
                                  INNER JOIN dbo.singleselection ss WITH (nolock) ON  ss.selectionid = s.selectionid  
                                  INNER JOIN dbo.multipleselection AS ms WITH (nolock)  ON s.selectionid = ms.selectionid  
                                  INNER JOIN submissiontxn st WITH (nolock) ON  st.multipleselectionid = ms.multipleselectionid  
                                  INNER JOIN submissionmaster sm WITH (nolock) ON  sm.submissionid = st.submissionid  
                                  INNER JOIN [dbo].[SubmissionByUser] sbu WITH (nolock) ON  sm.submissionid = sbu.submissionid  
                                  INNER JOIN [dbo].[RequirementStatusTxn] rst WITH (nolock) ON rst.requirementid = rm.requirementid  
                              WHERE isnull(rd.createddate, rm.createddate) BETWEEN @StartDate AND        @EndDate  
                                 AND rat.isrequirementassignedactive = 1  
                                 AND CAST(ms.actiontakendate as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
                                 AND rat.isprimary=1  
                                 AND rat.userid = um.userid  
                                 AND sbu.userid = um.userid  
                                 AND sm.submissionstatus = 2  
                                 AND ms.actiontaken = 3  
                                 AND ((@CountryID IS NULL AND 1=1) OR (@CountryID IS NOT NULL  AND RM.CountryID IN (@CountryID))) -- Added by Nipul P. on 03/17/2023  
                                 AND rst.statusid <> 14 -- CABID:10493  
                                    ),  
                   offerscore=isnull(offer.counts,0) --- 10 May 2022 Request from bhavin  
              FROM usermaster um WITH (nolock)        --submisison  
                LEFT JOIN ( SELECT userid ,  
                                 totalsubmissiongoals=submissiongoal ,  
                                 totalinterviewgoals= interviewgoal ,  
                                 totalhiresgoals=     hiresgoal ,  
                                 totalgpgoal=         gpgoal  
                            FROM   @DateWiseGoals )usergoal  ON  usergoal.userid=um.userid  
               LEFT JOIN  (  SELECT  count(ms.selectionid) AS counts,  
                                  msaction.userid  
                              FROM multipleselection ms WITH (nolock)   
         INNER JOIN submissiontxn st WITH (nolock)  ON st.multipleselectionid = ms.multipleselectionid  
                              INNER JOIN submissionmaster sm WITH (nolock) ON   sm.submissionid = st.submissionid  
                              INNER JOIN selection ss WITH (nolock) ON ss.selectionid = ms.selectionid  
                              INNER JOIN multipleselection msaction WITH (nolock) ON msaction.actiontaken = 3 AND msaction.selectionid = ms.selectionid  
                              INNER JOIN requirementmaster rm WITH(nolock) ON rm.requirementid=ss.requirementid  
                              WHERE(( @Inhouse>0 AND   1=1)  OR ( @Inhouse=0 AND( rm.clientid<>@InHouseClientID  
                                       OR (rm.requirementid IN (( SELECT requirementid  
                                                                   FROM  requirementassigntxn a WITH(nolock)  
                                                                     WHERE  a.requirementid = rm.requirementid  
                                                                        AND    a.userid = @LogInUserID AND  a.isrequirementassignedactive=1)  
                                                                UNION  
                                                                     SELECT requirementid  
                                                                        FROM  requirementusertxn a WITH(nolock)  
                                                                        WHERE a.requirementid = rm.requirementid  
                                                                        AND   a.teamlead= @LogInUserID  
                                                                UNION  
                                                                     SELECT requirementid  
                                                                       FROM  requirementusertxn a WITH(nolock)  
                                                                       WHERE a.requirementid = rm.requirementid  
                                                                       AND   a.accountmanager= @LogInUserID) ))))  
                                 AND ms.companyid = @CompanyID  
                                 AND CAST(ms.actiontakendate as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE) 
                                 AND sm.submissionstatus = 2  
         AND ((@CountryID IS NULL AND 1=1) OR (@CountryID IS NOT NULL AND RM.CountryID IN (@CountryID))) -- Added by Nipul P. on 03/17/2023  
                                 AND    ss.candidateid NOT IN ( SELECT candidateid  
                                                                     FROM   candidateportal WITH (nolock)  
                                                                        WHERE  portalnameid = 18 )  
                                                                     GROUP BY   msaction.userid )submission ON submission.userid = um.userid --shortlisted  
   -----------------------------------------------------------------------------------------------------------  
   -----------------------------------------------------------------------------------------------------------  
                   LEFT JOIN  (  SELECT userid ,  
                                        totalsubmissiongoals=submissiongoal ,  
                                        totalinterviewgoals= interviewgoal ,  
                                        totalhiresgoals=     hiresgoal ,  
                                        totalgpgoal=         gpgoal  
                                     FROM   @DateWiseGoals )usergoals ON usergoal.userid=um.userid  
                   LEFT JOIN (  SELECT  count(ms.selectionid) AS counts,  
                                         ms.userid  
                                   FROM  multipleselection ms WITH (nolock)  
                                   INNER JOIN selection ss WITH (nolock) ON  ss.selectionid = ms.selectionid  
                                   INNER JOIN requirementmaster rm WITH(nolock)ON rm.requirementid=ss.requirementid  
                 WHERE  ms.actiontaken IN (3,8,10)  
                                      AND (( @Inhouse>0 AND 1=1) OR (@Inhouse=0 AND (  rm.clientid<>@InHouseClientID  
                                            OR (rm.requirementid IN ((SELECT requirementid  
                                                                         FROM  requirementassigntxn a WITH(nolock)  
                                                                         WHERE a.requirementid = rm.requirementid  
                                                                          AND a.userid = @LogInUserID  
                                                                           AND a.isrequirementassignedactive=1)  
                                                                      UNION  
                                                                          SELECT requirementid  
                                                                          FROM   requirementusertxn a WITH(nolock)  
                                                                          WHERE  a.requirementid = rm.requirementid  
                                                                          AND    a.teamlead= @LogInUserID  
                                                                      UNION  
                                                                           SELECT requirementid  
                                                                            FROM   requirementusertxn a WITH(nolock)  
                                                                            WHERE  a.requirementid = rm.requirementid  
                                                                            AND    a.accountmanager= @LogInUserID) ))))  
                                      AND ms.companyid = @CompanyID  
                                      AND CAST(ms.actiontakendate as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
           AND ((@CountryID IS NULL AND 1=1) OR (@CountryID IS NOT NULL AND RM.CountryID IN (@CountryID))) -- Added by Nipul P. on 03/17/2023  
                                      AND    ss.candidateid NOT IN(SELECT candidateid  
                                                                    FROM   candidateportal WITH (nolock)  
                                                                    WHERE  portalnameid = 18 )  
                                                          GROUP BY   ms.userid )requestedreview ON requestedreview.userid = um.userid --CABID:10784  
      ---------------------------------------------------------------------------------------------------------  
      ---------------------------------------------------------------------------------------------------------  
             LEFT JOIN (  SELECT     count(ms.selectionid) AS counts,  
                                     msaction.userid  
                          FROM multipleselection ms WITH (nolock)  
                          INNER JOIN selection ss WITH (nolock) ON  ss.selectionid = ms.selectionid  
                          INNER JOIN multipleselection msaction WITH (nolock) ON  msaction.actiontaken = 3 AND  msaction.selectionid = ms.selectionid  
                          INNER JOIN requirementmaster rm WITH(nolock) ON  rm.requirementid=ss.requirementid  
                          WHERE (( @Inhouse>0 AND  1=1) OR ( @Inhouse=0 AND (rm.clientid<>@InHouseClientID  
                                   OR (rm.requirementid IN (( SELECT requirementid  
                                                              FROM   requirementassigntxn a WITH(nolock)  
                                                              WHERE  a.requirementid = rm.requirementid  
                                                              AND    a.userid = @LogInUserID  
                                                              AND    a.isrequirementassignedactive=1)  
                                                         UNION   
                    SELECT requirementid  
                                                   FROM   requirementusertxn a WITH(nolock)  
                                                               WHERE  a.requirementid = rm.requirementid  
                                                               AND    a.teamlead= @LogInUserID  
                                                         UNION  
                                                            SELECT requirementid  
                                                              FROM   requirementusertxn a WITH(nolock)  
                                                              WHERE  a.requirementid = rm.requirementid  
                           AND a.accountmanager= @LogInUserID) ))))  
                           AND ms.companyid = @CompanyID  
                           AND    ms.actiontaken = 4  
         AND ((@CountryID IS NULL AND 1=1)OR (@CountryID IS NOT NULL AND RM.CountryID IN (@CountryID))) -- Added by Nipul P. on 03/17/2023  
                           AND    CAST(ms.actiontakendate as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE) 
                           AND    ss.candidateid NOT IN(SELECT candidateid  
                                                          FROM   candidateportal WITH (nolock)  
                                                           WHERE  portalnameid = 18 )  
                                                          GROUP BY   msaction.userid ) shortlisted ON shortlisted.userid = um.userid ----Interview  
   ------------------------------------------------------------------------------------------------------------------------------------------  
   ----------------------------------------------------------------------------------------------------------------------------------------  
      LEFT JOIN (SELECT  count(1)  AS counts,  
          submissionbyuserid AS userid  
         FROM [dbo].[VW_Interview] i WITH(nolock)  
      INNER JOIN RequirementMaster RM  WITH(nolock) ON i.RequirementID = RM.RequirementID   
        WHERE ((@Inhouse>0 AND       1=1) OR (@Inhouse=0 AND (i.clientid<>@InHouseClientID  
          OR (i.requirementid IN ((SELECT requirementid  
                 FROM   requirementassigntxn a WITH(nolock)  
                 WHERE  a.requirementid = i.requirementid  
                 AND    a.userid = @LogInUserID  
                 AND    a.isrequirementassignedactive=1)  
               UNION  
               SELECT requirementid  
               FROM   requirementusertxn a WITH(nolock)  
               WHERE  a.requirementid = i.requirementid  
               AND    a.teamlead= @LogInUserID  
               UNION  
               SELECT   requirementid  
               FROM     requirementusertxn a WITH(nolock)  
               WHERE    a.requirementid = i.requirementid  
               AND      a.accountmanager= @LogInUserID) ))))  
        AND      CAST(i.actiontakendate as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE) 
        AND ((@CountryID IS NULL AND 1=1) OR (@CountryID IS NOT NULL AND RM.CountryID IN (@CountryID)))    
      GROUP BY submissionbyuserid ) interview ON interview.userid = um.userid ----Placement  
  ------------------------------------------------------------------------------------------------------------------------------------------  
  ----------------------------------------------------------------------------------------------------------------------------------------  
    LEFT JOIN ( SELECT  count(s.selectionid) AS counts,  
         msaction.userid  
        FROM  dbo.selection AS s WITH (nolock)  
        INNER JOIN dbo.singleselection ss WITH (nolock)ON ss.selectionid = s.selectionid  
        INNER JOIN dbo.multipleselection AS ms WITH (nolock)ON s.selectionid = ms.selectionid  
        INNER JOIN multipleselection msaction WITH (nolock) ON msaction.actiontaken = 3 AND        msaction.selectionid = ms.selectionid  
        INNER JOIN dbo.offeracceptedtxn AS oat WITH (nolock)ON oat.multipleselectionid = ms.multipleselectionid  
        INNER JOIN dbo.offeracceptedmaster AS oam WITH (nolock)ON oam.offeracceptedid = oat.offeracceptedid  
        LEFT OUTER JOIN employmentofferacceptedtxn eoatxn WITH (nolock)ON eoatxn.offeracceptedtxnid = oat.offeracceptedtxnid  
        LEFT OUTER JOIN employmentprojectstatusdetail epsd WITH (nolock)ON  epsd.employmentoatxnid = eoatxn.employmentoatxnid  
        LEFT OUTER JOIN employment e WITH (nolock)ON e.employmentoatxnid = eoatxn.employmentoatxnid  
        INNER JOIN  requirementmaster rm WITH(nolock)ON  rm.requirementid=s.requirementid  
        WHERE  (( @Inhouse>0 AND 1=1) OR ( @Inhouse=0 AND ( rm.clientid<>@InHouseClientID  
         OR ( rm.requirementid IN ( (SELECT requirementid  
                 FROM   requirementassigntxn a WITH(nolock)  
                 WHERE  a.requirementid = rm.requirementid  
                 AND    a.userid = @LogInUserID  
                 AND    a.isrequirementassignedactive=1)  
                UNION  
                   SELECT requirementid  
                   FROM   requirementusertxn a WITH(nolock)  
                   WHERE  a.requirementid = rm.requirementid  
                   AND    a.teamlead= @LogInUserID  
                UNION  
                 SELECT requirementid  
                 FROM   requirementusertxn a WITH(nolock)  
                 WHERE  a.requirementid = rm.requirementid  
                 AND    a.accountmanager= @LogInUserID) ))))  
         AND    ms.companyid = @CompanyID  
         AND    ss.actionid = 7  
         AND    ms.actiontaken = 7  
         AND ((@CountryID IS NULL AND 1=1)OR (@CountryID IS NOT NULL AND RM.CountryID IN (@CountryID))) -- Added by Nipul P. on 03/17/2023  
         AND    oam.hiringstatusid = 2  
         AND    cast(isnull(e.employmentstartdate, oam.offeracceptedstartdate) AS date) BETWEEN cast(isnull(@StartDate, isnull(e.employmentstartdate, oam.offeracceptedstartdate)) AS date) AND    cast(isnull(@EndDate, isnull(e.employmentstartdate, oam.offeracceptedstartdate)) AS date)  
         AND    s.candidateid NOT IN(SELECT candidateid  
              FROM   candidateportal WITH (nolock)  
              WHERE  portalnameid = 18 )  
       GROUP BY  msaction.userid ) placement ON placement.userid = um.userid ----submission comment  
  ------------------------------------------------------------------------------------------------------------------------------------------  
  ----------------------------------------------------------------------------------------------------------------------------------------  
     LEFT JOIN (SELECT count(s.selectionid) AS counts,  
        msaction.userid  
        FROM dbo.selection AS s WITH (nolock)  
        INNER JOIN dbo.singleselection ss WITH (nolock)ON   ss.selectionid = s.selectionid  
        INNER JOIN dbo.multipleselection AS ms WITH (nolock)ON  s.selectionid = ms.selectionid  
        INNER JOIN multipleselection msaction WITH (nolock)ON  msaction.actiontaken = 3 AND msaction.selectionid = ms.selectionid  
        INNER JOIN dbo.offeracceptedtxn AS oat WITH (nolock)ON oat.multipleselectionid = ms.multipleselectionid  
        INNER JOIN dbo.offeracceptedmaster AS oam WITH (nolock)ON oam.offeracceptedid = oat.offeracceptedid  
        LEFT OUTER JOIN employmentofferacceptedtxn eoatxn WITH (nolock)ON  eoatxn.offeracceptedtxnid = oat.offeracceptedtxnid  
        LEFT OUTER JOIN employmentprojectstatusdetail epsd WITH (nolock)ON epsd.employmentoatxnid = eoatxn.employmentoatxnid  
        LEFT OUTER JOIN employment e WITH (nolock)ON e.employmentoatxnid = eoatxn.employmentoatxnid  
       INNER JOIN  requirementmaster rm WITH(nolock)ON  rm.requirementid=s.requirementid  
      WHERE  (( @Inhouse>0 AND 1=1)OR (@Inhouse=0 AND ( rm.clientid<>@InHouseClientID  
         OR (rm.requirementid IN ((SELECT requirementid  
                FROM   requirementassigntxn a WITH(nolock)  
                WHERE  a.requirementid = rm.requirementid  
               AND  a.userid = @LogInUserID  
               AND  a.isrequirementassignedactive=1)  
               UNION  
               SELECT requirementid  
               FROM   requirementusertxn a WITH(nolock)  
               WHERE  a.requirementid = rm.requirementid  
               AND    a.teamlead= @LogInUserID  
               UNION  
               SELECT requirementid  
               FROM   requirementusertxn a WITH(nolock)  
               WHERE  a.requirementid = rm.requirementid  
               AND    a.accountmanager= @LogInUserID) ))))  
         AND ms.companyid = @CompanyID  
         AND ss.actionid = 7  
         AND ((@CountryID IS NULL AND 1=1)OR (@CountryID IS NOT NULL AND RM.CountryID IN (@CountryID))) -- Added by Nipul P. on 03/17/2023  
         AND    ms.actiontaken = 7  
         AND    CAST(ms.actiontakendate as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
         AND    s.candidateid NOT IN(SELECT candidateid  
               FROM   candidateportal WITH (nolock)  
               WHERE  portalnameid = 18 )  
      GROUP BY  msaction.userid ) offer ON  offer.userid = um.userid -- Offer -- 10 May 2022 Request from Bhavin  
  ------------------------------------------------------------------------------------------------------------------------------------------  
  ----------------------------------------------------------------------------------------------------------------------------------------  
     LEFT JOIN ( SELECT   count(1) counts,  
        ids.userid  
        FROM     intensitydetailselection ids WITH (nolock)  
                     INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = ids.SelectionID   
                     INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID = RM.RequirementID  
        WHERE    ids.companyid = @CompanyID  
        AND      CAST(ids.commentdate as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
        AND ((@CountryID IS NULL AND 1=1) OR (@CountryID IS NOT NULL AND RM.CountryID IN (@CountryID))) -- Added by Nipul P. on 03/17/2023  
    GROUP BY ids.userid) submissioncomment ON submissioncomment.userid = um.userid ----Calls  
  ------------------------------------------------------------------------------------------------------------------------------------------  
  ----------------------------------------------------------------------------------------------------------------------------------------  
   LEFT JOIN (  SELECT count(1) AS counts,  
         ccct.userid  
         FROM  callconversation cc WITH (nolock)  
         INNER JOIN candidatecallconversationtxn ccct WITH (nolock) ON  ccct.callconversationid = cc.callconversationid  
         LEFT JOIN  requirementmaster rm WITH(nolock) ON  rm.requirementid=ccct.requirementid  
        WHERE (( @Inhouse>0  AND        1=1)  OR (@Inhouse=0 AND ( rm.clientid<>@InHouseClientID  
          OR isnull(rm.requirementid,0)=0   
         OR (rm.requirementid IN ( (SELECT requirementid  
                FROM   requirementassigntxn a WITH(nolock)  
                WHERE  a.requirementid = rm.requirementid  
                AND    a.userid = @LogInUserID  
                AND    a.isrequirementassignedactive=1)  
               UNION  
                 SELECT requirementid  
                 FROM   requirementusertxn a WITH(nolock)  
                 WHERE  a.requirementid = rm.requirementid  
                 AND    a.teamlead= @LogInUserID  
              UNION  
                 SELECT requirementid  
                 FROM   requirementusertxn a WITH(nolock)  
                 WHERE  a.requirementid = rm.requirementid  
                 AND    a.accountmanager= @LogInUserID) ))))  
        AND    cc.companyid = @CompanyID  
        AND    CAST(candidatecallconversationdate as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)  
        AND    templateid NOT       IN(12,19) --Otrher then Voice Message  
        AND ((@CountryID IS NULL AND 1=1) OR (@CountryID IS NOT NULL AND RM.CountryID IN (@CountryID))) -- Added by Nipul P. on 03/17/2023  
        AND    ccct.candidateid NOT IN (SELECT candidateid  
                FROM   candidateportal WITH (nolock)  
                WHERE  portalnameid = 18 )  
       GROUP BY ccct.userid ) calls ON calls.userid = um.userid --Email  
  ------------------------------------------------------------------------------------------------------------------------------------------  
  ----------------------------------------------------------------------------------------------------------------------------------------  
   LEFT JOIN(SELECT count(1) AS counts,  
         ccct.userid  
        FROM callconversation cc WITH (nolock)  
        INNER JOIN candidatecallconversationtxn ccct WITH (nolock)ON ccct.callconversationid = cc.callconversationid  
        LEFT JOIN  requirementmaster rm WITH(nolock)ON rm.requirementid=ccct.requirementid  
        WHERE  (( @Inhouse>0 AND 1=1)OR  ( @Inhouse=0 AND (rm.clientid<>@InHouseClientID  
           OR  isnull(rm.requirementid,0)=0  
           OR (rm.requirementid IN ( (SELECT requirementid  
                FROM   requirementassigntxn a WITH(nolock)  
                WHERE  a.requirementid = rm.requirementid  
                AND    a.userid = @LogInUserID  
                AND    a.isrequirementassignedactive=1)  
               UNION  
                 SELECT requirementid  
                 FROM   requirementusertxn a WITH(nolock)  
                 WHERE  a.requirementid = rm.requirementid  
                 AND    a.teamlead= @LogInUserID  
              UNION  
                 SELECT requirementid  
                 FROM   requirementusertxn a WITH(nolock)  
                 WHERE  a.requirementid = rm.requirementid  
                 AND    a.accountmanager= @LogInUserID) ))))  
         AND    cc.companyid = @CompanyID  
         AND ((@CountryID IS NULL AND 1=1)   
         OR (@CountryID IS NOT NULL AND RM.CountryID IN (@CountryID))) -- Added by Nipul P. on 03/17/2023  
         AND  CAST(candidatecallconversationdate as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
         AND  templateid IN(12,19) --Voice Message  
         AND    ccct.candidateid NOT IN  ( SELECT candidateid  
                 FROM   candidateportal WITH (nolock)  
                  WHERE  portalnameid = 18 )  
         GROUP BY   ccct.userid ) voicecalls  ON   voicecalls.userid = um.userid --Email  
   ------------------------------------------------------------------------------------------------------------------------------------------  
  ----------------------------------------------------------------------------------------------------------------------------------------  
   LEFT JOIN ( SELECT     count(1) AS counts,  
       etc.userid  
        FROM       emailtocandidate etc WITH (nolock)  
        INNER JOIN emailtocandidatetxn extx WITH (nolock)ON  extx.emailtocandidateid = etc.emailtocandidateid  
        LEFT JOIN  requirementmaster rm WITH(nolock)ON rm.requirementid=etc.requirementid  
        WHERE (( @Inhouse>0 AND 1=1)OR  ( @Inhouse=0 AND (rm.clientid<>@InHouseClientID  
        OR  isnull(rm.requirementid,0)=0  
           OR (rm.requirementid IN ( (SELECT requirementid  
                FROM   requirementassigntxn a WITH(nolock)  
                WHERE  a.requirementid = rm.requirementid  
                AND    a.userid = @LogInUserID  
                AND    a.isrequirementassignedactive=1)  
               UNION  
                 SELECT requirementid  
                 FROM   requirementusertxn a WITH(nolock)  
                 WHERE  a.requirementid = rm.requirementid  
                 AND    a.teamlead= @LogInUserID  
              UNION  
                 SELECT requirementid  
                 FROM   requirementusertxn a WITH(nolock)  
                 WHERE  a.requirementid = rm.requirementid  
                 AND    a.accountmanager= @LogInUserID) ))))  
       AND   etc.companyid = @CompanyID  
       AND ((@CountryID IS NULL AND 1=1) OR (@CountryID IS NOT NULL AND RM.CountryID IN (@CountryID))) -- Added by Nipul P. on 03/17/2023  
       AND  etc.requirementid IS NOT NULL  
       AND  CAST(etc.emailsentdate as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
     GROUP BY etc.userid ) emails ON emails.userid = um.userid --Actual Requirement Assign  
   ------------------------------------------------------------------------------------------------------------------------------------------  
  ----------------------------------------------------------------------------------------------------------------------------------------  
   LEFT JOIN ( 
   
		SELECT count(1) AS counts,  
       userid  
      FROM requirementassigntxn WITH(nolock)  
      INNER JOIN requirementmaster WITH(nolock)ON  requirementassigntxn.requirementid = requirementmaster.requirementid  
      LEFT JOIN requirementstatustxn WITH(nolock) ON  requirementstatustxn.RequirementID = requirementmaster.requirementid  
      WHERE requirementmaster.companyid = @CompanyID  
		  AND  isrequirementassignedactive = 1  
		  AND  CAST(requirementassigntxn.RequirementAssignDate  as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
		  AND  isprimary = 1  
		  AND ((@CountryID IS NULL AND 1=1)OR (@CountryID IS NOT NULL AND requirementmaster.CountryID IN (@CountryID))) -- Added by Nipul P. on 03/17/2023  
		AND   requirementstatustxn.statusid <> 14 -- CABID:10493  
     GROUP BY   userid 
	 
	 ) reqassign ON reqassign.userid = um.userid --Assign Requirement  
  ------------------------------------------------------------------------------------------------------------------------------------------  
  ----------------------------------------------------------------------------------------------------------------------------------------  
           LEFT JOIN ( SELECT   min(useractivefromdate) useractivefromdate,  
                          uaf.userid  
                        FROM     useractivefrom uaf WITH (nolock)  
                      GROUP BY uaf.userid ) useractivefrom  ON   useractivefrom.userid = um.userid  
           INNER JOIN  locationmaster lm WITH (nolock) ON  lm.locationid = um.locationid  
           INNER JOIN (SELECT   userid,  
                                uct.companyid  
                        FROM     usercompanytxn uct WITH (nolock)  
                        WHERE    companyid = @CompanyID   
                        GROUP BY userid, companyid ) uct ON uct.userid = um.userid  
           INNER JOIN  @tblUser ura  ON   ura.userid = um.userid  
           INNER JOIN  usermaster tlum WITH (nolock)ON              tlum.userid = ura.parentuserid  
           LEFT JOIN  userreportauthority reportinguser WITH (nolock)ON  reportinguser.userid = um.userid  
           LEFT JOIN  usermaster parentreportinguser WITH (nolock) ON parentreportinguser.userid = reportinguser.parentuserid AND parentreportinguser.IsActive=1
           LEFT JOIN  rolemaster userroles WITH(nolock)ON userroles.roleid=um.roleid  
           LEFT JOIN  rolemaster parentroles WITH(nolock)ON  parentroles.roleid=parentreportinguser.roleid  
           LEFT JOIN  #gptable gp ON gp.userid=um.userid  
        WHERE um.roleid IN(2, 8, 35,36,13,14, 28,12)  
             AND parentreportinguser.displayusername IS NOT NULL  

--            AND (  
--                (UM.UserID in (SELECT UserID FROM #Users)  
--                    OR TLUM.UserID in (SELECT UserID FROM #Users))  
--             )  
               )  
               SELECT     
     UserID   
     ,DisplayUserName   
     ,Submission   
     ,RequestedReview   
     ,SubmissionComment   
     ,Shortlisted   
     ,Interview   
     ,Hires   
     ,Calls   
     ,VoiceCalls   
     ,Emails   
     ,ActualRequirementAssign   
     ,SubmissionGoal    
     ,InterviewGoal   
     ,HiresGoal   
     ,SubmissionTargetAchieved   
     ,InterviewTargetAchieved   
     ,HiresTargetAchieved   
     ,GrossProfitGoal   
     ,GrossProfit   
     ,GrossProfitTargetAchieved   
     ,DateOfJoining   
     ,LocationName   
     ,TeamLead   
     ,TotalCount   
     ,UserAttendance   
     ,DaysDiff   
     ,UserRole   
     ,ParentRole   
     ,RequirementsAttended   
     ,OfferScore  
     ,RequirementResponseRate= CONVERT(decimal(9,2), (((CONVERT(decimal(9,2),(cast( isnull(requirementsattended,0) AS decimal)))) ) * 100 ) / (CONVERT(decimal(9,2),(cast(isnull(actualrequirementassign,1) AS decimal)))))  
     FROM  recs   
      WHERE ((@companyID =1 And ISNULL(Submission,0) >= 0 ) OR (@CompanyID=14 AND 1=1))  
	             
               ORDER BY displayusername offset @firstRecord rows  
               FETCH next @pageSize rows only OPTION(recompile);  
                 
               drop TABLE #gpmtable  
               DROP TABLE #gptable  
               --================================================  
               SET nocount OFF;  
             end try  
             BEGIN catch  
               EXEC usperrorhandling;  
             end catch;  
           end;

GO

