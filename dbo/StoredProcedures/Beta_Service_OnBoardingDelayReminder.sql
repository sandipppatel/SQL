CREATE PROCEDURE [dbo].[Beta_Service_OnBoardingDelayReminder]  
--===============================================  
-- Author  : Sweta Rana  
-- Created date:  23-1-2020  
-- Description  : Notification to Onboarding Executive if OnBoarding process not started within 5 days  
-- Parameters : EXEC [Beta_Service_OnBoardingDelayReminder]  
--===============================================  
/*----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.      UpdatedDate              UpdatedBy                  Description  
1.         26-Nov-2025            Ravisha                    Remove W2 requirements as requested by Elizabeth in Email  
----------------------------------------------------------------------------------------------------  
*/  
AS  
  BEGIN  
    BEGIN try  
      --SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
      DECLARE @CompanyID          TINYINT = 1, @IncludeContractType varchar(20) = NULL  
      DECLARE @NumberOfDaysPassed INT = 5  
      DECLARE @tableHTML          NVARCHAR(max)  
      DECLARE @Table              NVARCHAR(max) = ''  
      DECLARE @SiteUrl            VARCHAR(500)  
      SELECT @SiteUrl=keyvalue  
      FROM   appconfig WITH(nolock)  
      WHERE  companyid=1  
      AND    keytext='TalentArbor.SiteUrl'  
      SET nocount ON;  
      IF Object_id('tempdb..#OnBoardingPendingList') IS NOT NULL  
      BEGIN  
        DROP TABLE #onboardingpendinglist;  
        
      END;  
      IF Object_id('tempdb..#HiredPendingList') IS NOT NULL  
      BEGIN  
        DROP TABLE #hiredpendinglist;  
        
      END;  
      IF Object_id('tempdb..#FinalRecordList') IS NOT NULL  
      BEGIN  
        DROP TABLE #finalrecordlist;  
        
      END;  
      IF Object_id('tempdb..#RecordList') IS NOT NULL  
      BEGIN  
        DROP TABLE #recordlist;  
        
      END;   
    SELECT @IncludeContractType = KeyValue FROM AppConfig with(nolock) where keytext = 'ContractTypetoInclude'  
  
      ;WITH hired AS  
      (  
                      SELECT DISTINCT cbd.candidatename AS consultant,  
                                      s.selectionid,  
                                      cm.candidateid,  
                                      rm.requirementid,  
                                      cl.clientid,  
                                      oam.contracttypeid,  
                                      employmentstartdate=Isnull(e.employmentstartdate,oam.offeracceptedstartdate),--if not saved in emplyment  
                                      employmentenddate=Isnull(enddate.eedate,oam.offeracceptedenddate) ,  
                                      cl.clientaccounttypeid ,  
                                      epsd.employmentprojectstatusmasterid ,  
                                      hsm.hiringstatusid ,  
                                      rm.requirementcode AS jobcode ,  
                                      oam.createddate    AS createddate ,  
                                      dayspassed = ((Datediff(dd, CONVERT( VARCHAR, oam.createddate, 110), CONVERT(VARCHAR, Getdate(), 110)) + 1)-(Datediff(wk, CONVERT(VARCHAR, oam.createddate, 110), CONVERT(VARCHAR, Getdate(), 110)) * 2)-(  
                                      CASE  
                                                      WHEN datename(dw, CONVERT(varchar, oam.createddate, 110)) = 'Sunday' THEN 1  
                                                      ELSE 0  
                                      END)-(  
                                      case  
                                                      WHEN datename(dw, CONVERT(varchar, getdate(), 110)) = 'Saturday' THEN 1  
                                                      ELSE 0  
                                      END)),  
                                      jobtitletext       AS jobtitle,  
                                      cbd.candidatename  AS candidatename,  
                                      um.displayusername AS onboardingexecutivename,  
                                      um.userid          AS onboardingexecutiveid  
                      FROM            selection s WITH(nolock)  
                      INNER JOIN      singleselection ss WITH(nolock)  
                      ON              s.selectionid=ss.selectionid  
                      INNER JOIN      candidatemaster cm WITH(nolock)  
                      ON              cm.candidateid=s.candidateid  
                      INNER JOIN      requirementmaster rm WITH(nolock)  
                      ON              s.requirementid=rm.requirementid  
                      INNER JOIN      clientmaster cl WITH(nolock)  
                      ON              rm.clientid=cl.clientid  
                      INNER JOIN      multipleselection ms WITH(nolock)  
                      ON              ms.selectionid=s.selectionid  
                      INNER JOIN      offeracceptedtxn oat WITH(nolock)  
                      ON              oat.multipleselectionid=ms.multipleselectionid  
                      INNER JOIN      offeracceptedmaster oam WITH(nolock)  
                      ON              oam.offeracceptedid=oat.offeracceptedid  
                      LEFT OUTER JOIN employmentofferacceptedtxn eotxn WITH(nolock)  
                      ON              eotxn.offeracceptedtxnid=oat.offeracceptedtxnid  
                      INNER JOIN      hiringstatusmaster hsm WITH(nolock)  
                      ON              hsm.hiringstatusid=oam.hiringstatusid  
                      LEFT JOIN       employmentprojectstatusdetail epsd WITH(nolock)  
                      ON              epsd.employmentoatxnid = eotxn.employmentoatxnid  
                      LEFT JOIN       candidatecontacttxn cctx WITH(nolock)  
                      ON              cctx.candidateid=cm.candidateid --Change made by Nehal  
                      LEFT JOIN       vw_candidatebasicdetail cbd  
                      ON              cm.candidateid=cbd.candidateid  
                      LEFT OUTER JOIN employment e WITH(nolock)  
                      ON              eotxn.employmentoatxnid=e.employmentoatxnid  
                      LEFT OUTER JOIN  
                                      (  
                                             SELECT employmentoatxnid ,  
                                                    employmentexpectedenddate AS eedate  
                                             FROM   employmentend ED WITH(nolock)  
                                             WHERE  modifieddate =  
                                                    (  
                                                             SELECT   Max(ed1.modifieddate)  
                                                             FROM     employmentend ED1 WITH(nolock)  
                                                             WHERE    ed.employmentoatxnid = ed1.employmentoatxnid  
                                                             GROUP BY ed1.employmentoatxnid) ) enddate  
                      ON              enddate.employmentoatxnid = eotxn.employmentoatxnid  
                      LEFT JOIN       onboardingexecutivetxn onbroadexe WITH(nolock)  
                      ON              onbroadexe.offeracceptedid=oam.offeracceptedid  
                      LEFT JOIN       clienthiringdocument chd  
                      ON              e.employmentoatxnid=chd.employmentoatxnid  
                      INNER JOIN      jobtitlemaster jtm WITH(nolock)  
                      ON              rm.jobtitleid=jtm.jobtitleid  
                      LEFT JOIN       onboardingexecutivetxn obe WITH(nolock)  
                      ON              obe.offeracceptedid=oam.offeracceptedid  
                      LEFT JOIN       usermaster um WITH(nolock)  
                      ON              obe.userid=um.userid  
                      WHERE           s.companyid=1  
                      AND             ss.actionid=7  
                      AND             ms.actiontaken=7  
                      AND             clientaccounttypeid=1  
                      AND             (  
                                                      hsm.hiringstatusid =2  
                                      AND             employmentprojectstatusmasterid IN (1,10,11))  
                      AND             chd.isdocumentverified=0  
       AND OAM.ContractTypeID IN (SELECT CAST(value AS INT) FROM STRING_SPLIT(@IncludeContractType, ','))  
                      AND             cl.clientid <>110)  
      SELECT *  
      INTO   #hiredpendinglist  
      FROM   hired ;  
        
      WITH onboarding AS  
      (  
                      SELECT DISTINCT cbd.candidatename AS consultant,  
                                      s.selectionid,  
                                      cm.candidateid,  
                                      rm.requirementid,  
                                      cl.clientid,  
                                      oam.contracttypeid,  
                                      employmentstartdate=Isnull(e.employmentstartdate,oam.offeracceptedstartdate),--if not saved in emplyment  
                                      employmentenddate=Isnull(enddate.eedate,oam.offeracceptedenddate) ,  
                                      cl.clientaccounttypeid ,  
                                      epsd.employmentprojectstatusmasterid ,  
                                      hsm.hiringstatusid ,  
                                      rm.requirementcode AS jobcode ,  
                                      oam.createddate    AS createddate ,  
                                      dayspassed = ((Datediff(dd, CONVERT( VARCHAR, oam.createddate, 110), CONVERT(VARCHAR, Getdate(), 110)) + 1)-(Datediff(wk, CONVERT(VARCHAR, oam.createddate, 110), CONVERT(VARCHAR, Getdate(), 110)) * 2)-(  
                                      CASE  
                                                      WHEN Datename(dw, CONVERT(VARCHAR, oam.createddate, 110)) = 'Sunday' THEN 1  
                                                      ELSE 0  
                                      END)-(  
                                      CASE  
                                                      WHEN Datename(dw, CONVERT(VARCHAR, Getdate(), 110)) = 'Saturday' THEN 1  
                                                      ELSE 0  
                                      END)),  
                                      jobtitletext       AS jobtitle,  
                                      cbd.candidatename  AS candidatename,  
                                      um.displayusername AS onboardingexecutivename,  
                                      um.userid          AS onboardingexecutiveid  
                      FROM            selection S WITH(nolock)  
                      INNER JOIN      singleselection SS WITH(nolock)  
                      ON              s.selectionid=ss.selectionid  
                      INNER JOIN      candidatemaster CM WITH(nolock)  
                      ON              cm.candidateid=s.candidateid  
                      INNER JOIN      requirementmaster RM WITH(nolock)  
                      ON              s.requirementid=rm.requirementid  
                      INNER JOIN      clientmaster CL WITH(nolock)  
                      ON              rm.clientid=cl.clientid  
                      INNER JOIN      multipleselection MS WITH(nolock)  
                      ON              ms.selectionid=s.selectionid  
                      INNER JOIN      offeracceptedtxn OAT WITH(nolock)  
                      ON              oat.multipleselectionid=ms.multipleselectionid  
                      INNER JOIN      offeracceptedmaster OAM WITH(nolock)  
                      ON              oam.offeracceptedid=oat.offeracceptedid  
                      LEFT OUTER JOIN employmentofferacceptedtxn EOTxn WITH(nolock)  
                      ON              eotxn.offeracceptedtxnid=oat.offeracceptedtxnid  
                      INNER JOIN      hiringstatusmaster HSM WITH(nolock)  
                      ON              hsm.hiringstatusid=oam.hiringstatusid  
                      LEFT JOIN       employmentprojectstatusdetail EPSD WITH(nolock)  
                      ON              epsd.employmentoatxnid = eotxn.employmentoatxnid  
                      LEFT JOIN       candidatecontacttxn CCTX WITH(nolock)  
                      ON              cctx.candidateid=cm.candidateid --Change made by Nehal  
                      LEFT JOIN       vw_candidatebasicdetail CBD  
                      ON              cm.candidateid=cbd.candidateid  
                      LEFT OUTER JOIN employment E WITH(nolock)  
                      ON              eotxn.employmentoatxnid=e.employmentoatxnid  
                      LEFT OUTER JOIN  
                                      (  
                                             SELECT employmentoatxnid ,  
                                                    employmentexpectedenddate AS eedate  
                                             FROM   employmentend ED WITH(nolock)  
                                             WHERE  modifieddate =  
                                                    (  
                                                             SELECT   Max(ed1.modifieddate)  
                                                             FROM     employmentend ED1 WITH(nolock)  
                                                             WHERE    ed.employmentoatxnid = ed1.employmentoatxnid  
                                                             GROUP BY ed1.employmentoatxnid) ) enddate  
                      ON              enddate.employmentoatxnid = eotxn.employmentoatxnid  
                      LEFT JOIN       onboardingexecutivetxn OnBroadExe WITH(nolock)  
                      ON              onbroadexe.offeracceptedid=oam.offeracceptedid  
                      LEFT JOIN       clienthiringdocument CHD  
                      ON              e.employmentoatxnid=chd.employmentoatxnid  
                      INNER JOIN      jobtitlemaster JTM WITH(nolock)  
                      ON              rm.jobtitleid=jtm.jobtitleid  
                      LEFT JOIN       onboardingexecutivetxn OBE WITH(nolock)  
                      ON              obe.offeracceptedid=oam.offeracceptedid  
                      LEFT JOIN       usermaster UM WITH(nolock)  
                      ON              obe.userid=um.userid  
                      WHERE           ss.actionid = 7  
                      AND             ms.actiontaken = 7  
                      AND             hsm.hiringstatusid =1  
                      AND             chd.isdocumentverified=0   
       AND OAM.ContractTypeID IN (SELECT CAST(value AS INT) FROM STRING_SPLIT(@IncludeContractType, ',')))  
      SELECT *  
      INTO   #onboardingpendinglist  
      FROM   onboarding  
      SELECT *  
      INTO   #recordlist  
      FROM   #hiredpendinglist  
      UNION ALL  
      SELECT *  
      FROM   #onboardingpendinglist  
      SELECT   candidatename AS consultant,  
               jobcode,  
               jobtitle ,  
               Isnull(onboardingexecutivename,'--')              AS executivename,  
               Isnull(CONVERT(VARCHAR(10),createddate,101),'--') AS createddate ,  
               dayspassed                                        AS pendingdays,  
               requirementid,  
               candidateid,  
               onboardingexecutiveid  
      INTO     #finalrecordlist  
      FROM     #recordlist  
      WHERE    dayspassed > @NumberOfDaysPassed  
      ORDER BY onboardingexecutiveid,  
               onboardingexecutivename DESC  
      --SELECT * from #FinalRecordList  
      IF  
          (  
          SELECT Count(0)  
          FROM   #finalrecordlist)>0  
      BEGIN  
        SELECT   @Table = @Table +'<tr style="background-color: #ffffff;">' + '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a href="'+@SiteUrl+'TalentManagement/Candidate/Details/'+Ltrim(Rtrim(Str(
candidateid)))+'">'+ consultant+ '</td>' + '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a href="'+@SiteUrl+'TalentManagement/Requirement/Details/'+Ltrim(Rtrim(Str(requirementid)))+'">' + jobcode+ 
'<a></td>' + '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf; ">'+ jobtitle + '</td>' + '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: c
enter;">'+ executivename+ '</td>' + '<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf; text-align: center;">'+ Cast(createddate AS VARCHAR) + '</td>' + '<td style="font-size: 12px;border-width: 1px;paddin
g: 8px;border-style: solid;border-color: #dfdfdf;text-align: center; ">'+ Cast(pendingdays AS VARCHAR) + '</td>' + '</tr>'  
        FROM     #finalrecordlist  
        ORDER BY executivename ASC  
        SET @tableHTML = N'<table border="1" align="center" cellpadding="2" cellspacing="0" style=”color:purple;font-family:arial,helvetica,sans-serif;text-align:center;" >' + N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">       
  <th style="width: 110px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: center;">Consultants</th>     <th style="width: 100px;font-size: 12px;background-color: #C5C6C6;border
-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: center;">Requirement Code</th>     <th style="width: 160px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;te
xt-align: center;">Job Title</th>         <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: center;">Executive Name</th>     <th style="width: 95px;font-si
ze: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: center;">Start Date</th>     <th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-sty
le: solid;border-color: #dfdfdf;text-align: center;">No. of days Pending</th>     </tr>' + @Table + N'</table>'  
      END  

	  IF (@tableHTML IS NOT NULL AND @tableHTML <> '')
	  BEGIN
		SELECT @tableHTML AS html  
	  END

      SET nocount OFF;  
    END try  
    BEGIN catch  
      EXEC usperrorhandling;  
    END catch;  
  END;

GO

